import 'dart:async';

import 'sync_controller.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/recipe_constants.dart';
import '../models/ingredient_model.dart';
import '../services/ingredient_service.dart';

class IngredientsController extends ChangeNotifier {
  final List<IngredientModel> _ingredients = [];
  final IngredientService? _ingredientService;
  final String? _userId;
  final SyncController? syncController;
  bool lastWritePending = false;

  StreamSubscription<List<IngredientModel>>? _subscription;

  String _searchQuery = '';
  String? _errorMessage;
  String? _operationError;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isDisposed = false;

  int _subscriptionVersion = 0;

  static const int maxIngredientNameLength = 100;

  IngredientsController({
    List<IngredientModel> initialIngredients = const [],
    IngredientService? ingredientService,
    String? userId,
    this.syncController,
  }) : _ingredientService = ingredientService,
       _userId = userId {
    if (ingredientService != null &&
        (userId == null || userId.trim().isEmpty)) {
      throw ArgumentError('Authenticated user ID is required.');
    }

    for (final ingredient in initialIngredients) {
      if (!_isValidIngredient(ingredient) ||
          getIngredientById(ingredient.id) != null ||
          isDuplicateName(ingredient.name)) {
        throw ArgumentError('Invalid or duplicate initial ingredient.');
      }

      _ingredients.add(ingredient);
    }

    if (_ingredientService != null) {
      unawaited(loadIngredients());
    }
  }

  List<IngredientModel> get ingredients => List.unmodifiable(_ingredients);

  String get searchQuery => _searchQuery;

  String? get userId => _userId;

  String? get errorMessage => _errorMessage;

  String? get operationError => _operationError;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasError => _errorMessage != null;

  bool get isBackendEnabled => _ingredientService != null;

  int get ingredientCount => _ingredients.length;

  bool get hasIngredients => _ingredients.isNotEmpty;

  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;

  List<IngredientModel> get filteredIngredients {
    final query = IngredientModel.normalizeName(_searchQuery);

    if (query.isEmpty) {
      return List.unmodifiable(_ingredients);
    }

    return List.unmodifiable(
      _ingredients.where(
        (ingredient) => ingredient.normalizedName.contains(query),
      ),
    );
  }

  int get resultCount => filteredIngredients.length;

  Set<String> get availableIngredientNames => Set.unmodifiable(
    _ingredients.map((ingredient) => ingredient.normalizedName),
  );

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadIngredients() async {
    final service = _ingredientService;
    final userId = _userId;

    if (_isDisposed || service == null || userId == null) {
      return;
    }

    final subscriptionVersion = ++_subscriptionVersion;

    _isLoading = true;
    _errorMessage = null;
    _notifySafely();

    try {
      await _subscription?.cancel();

      if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
        return;
      }

      _subscription = service
          .watchIngredients(userId)
          .listen(
            (ingredients) {
              if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
                return;
              }

              _ingredients
                ..clear()
                ..addAll(ingredients);

              _isLoading = false;
              _errorMessage = null;
              _notifySafely();
            },
            onError: (Object error) {
              if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
                return;
              }

              _isLoading = false;
              _errorMessage =
                  'Unable to load your ingredients. Please try again.';

              _notifySafely();
            },
          );
    } catch (_) {
      if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
        return;
      }

      _isLoading = false;
      _errorMessage = 'Unable to load your ingredients. Please try again.';

      _notifySafely();
    }
  }

  Future<void> retry() => loadIngredients();

  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }

    _searchQuery = query;
    _notifySafely();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) {
      return;
    }

    _searchQuery = '';
    _notifySafely();
  }

  IngredientModel? getIngredientById(String id) {
    for (final ingredient in _ingredients) {
      if (ingredient.id == id) {
        return ingredient;
      }
    }

    return null;
  }

  bool isDuplicateName(String name, {String? excludeId}) {
    final normalizedName = IngredientModel.normalizeName(name);

    return _ingredients.any(
      (ingredient) =>
          ingredient.id != excludeId &&
          ingredient.normalizedName == normalizedName,
    );
  }

  String? validateName(String? value, {String? excludeId}) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Please enter an ingredient name.';
    }

    if (name.length > maxIngredientNameLength) {
      return 'Ingredient name cannot exceed 100 characters.';
    }

    if (isDuplicateName(name, excludeId: excludeId)) {
      return 'This ingredient already exists.';
    }

    return null;
  }

  String? validateQuantity(String? value) {
    final quantity = double.tryParse(value?.trim() ?? '');

    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return 'Enter a valid quantity greater than zero.';
    }

    return null;
  }

  String? validateUnit(String? value) {
    if (value == null || !RecipeConstants.units.contains(value)) {
      return 'Please select a valid unit.';
    }

    return null;
  }

  bool _isValidIngredient(IngredientModel ingredient, {String? excludeId}) {
    return ingredient.id.trim().isNotEmpty &&
        validateName(ingredient.name, excludeId: excludeId) == null &&
        validateQuantity(ingredient.quantity.toString()) == null &&
        validateUnit(ingredient.unit) == null &&
        ingredient.normalizedName ==
            IngredientModel.normalizeName(ingredient.name) &&
        ingredient.version >= 1;
  }

  String generateIngredientId() {
    final service = _ingredientService;
    final userId = _userId;

    if (service != null && userId != null) {
      return service.generateIngredientId(userId);
    }

    return 'ingredient_${DateTime.now().microsecondsSinceEpoch}';
  }

  IngredientModel _buildIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
  }) {
    final now = DateTime.now();

    return IngredientModel(
      id: id,
      name: name.trim().replaceAll(RegExp(r'\s+'), ' '),
      normalizedName: IngredientModel.normalizeName(name),
      quantity: quantity,
      unit: unit,
      createdAt: now,
      updatedAt: now,
      version: 1,
    );
  }

  IngredientModel _buildUpdatedIngredient({
    required IngredientModel original,
    required String name,
    required double quantity,
    required String unit,
  }) {
    return original.copyWith(
      name: name.trim().replaceAll(RegExp(r'\s+'), ' '),
      normalizedName: IngredientModel.normalizeName(name),
      quantity: quantity,
      unit: unit,
      updatedAt: DateTime.now(),
      version: original.version + 1,
    );
  }

  bool addIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
  }) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    if (getIngredientById(id) != null) {
      return false;
    }

    final ingredient = _buildIngredient(
      id: id,
      name: name,
      quantity: quantity,
      unit: unit,
    );

    if (!_isValidIngredient(ingredient)) {
      return false;
    }

    _ingredients.add(ingredient);
    _notifySafely();

    return true;
  }

  bool updateIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
  }) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    final index = _ingredients.indexWhere((ingredient) => ingredient.id == id);

    if (index == -1) {
      return false;
    }

    final updated = _buildUpdatedIngredient(
      original: _ingredients[index],
      name: name,
      quantity: quantity,
      unit: unit,
    );

    if (!_isValidIngredient(updated, excludeId: id)) {
      return false;
    }

    _ingredients[index] = updated;
    _notifySafely();

    return true;
  }

  bool deleteIngredient(String id) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    final index = _ingredients.indexWhere((ingredient) => ingredient.id == id);

    if (index == -1) {
      return false;
    }

    _ingredients.removeAt(index);
    _notifySafely();

    return true;
  }

  bool _rejectOperation(String message) {
    _operationError = message;
    _notifySafely();

    return false;
  }

  String _getOperationError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Permission denied or ingredient version changed. '
              'Refresh your ingredients and try again.';

        case 'unavailable':
          return 'Unable to connect to the database. '
              'Please try again.';

        case 'not-found':
          return 'The selected ingredient no longer exists.';

        case 'unauthenticated':
          return 'Please log in again.';

        case 'aborted':
        case 'failed-precondition':
          return 'The ingredient could not be saved. '
              'Refresh your ingredients and try again.';

        default:
          return 'Unable to complete the operation. '
              'Please try again.';
      }
    }

    if (error is ArgumentError) {
      return 'Invalid ingredient details. '
          'Please check your information.';
    }

    return 'Something went wrong. Please try again.';
  }

  Future<bool> _executeOperation(Future<void> Function() operation) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    _isSaving = true;
    _operationError = null;
    _notifySafely();

    try {
      lastWritePending = false;
      final sync = syncController;
      if (sync == null) {
        await operation();
      } else {
        final status = await sync.executeWrite(operation);
        lastWritePending = status == WriteStatus.pending;
        if (status == WriteStatus.failed) {
          _operationError = sync.errorMessage;
          return false;
        }
      }
      return true;
    } catch (error) {
      _operationError = _getOperationError(error);
      return false;
    } finally {
      _isSaving = false;
      _notifySafely();
    }
  }

  Future<bool> createIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
  }) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _ingredientService;
    final userId = _userId;

    if (service == null || userId == null) {
      return addIngredient(id: id, name: name, quantity: quantity, unit: unit);
    }

    if (_isLoading || hasError) {
      return _rejectOperation(
        'Please load your ingredients before adding a new one.',
      );
    }

    if (getIngredientById(id) != null) {
      return _rejectOperation('The ingredient already exists.');
    }

    final validationError =
        validateName(name) ??
        validateQuantity(quantity.toString()) ??
        validateUnit(unit);

    if (validationError != null) {
      return _rejectOperation(validationError);
    }

    final ingredient = _buildIngredient(
      id: id,
      name: name,
      quantity: quantity,
      unit: unit,
    );

    if (!_isValidIngredient(ingredient)) {
      return _rejectOperation('Invalid ingredient details.');
    }

    return _executeOperation(
      () => service.createIngredient(userId, ingredient),
    );
  }

  Future<bool> saveUpdatedIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
    required int expectedVersion,
  }) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _ingredientService;
    final userId = _userId;

    if (service == null || userId == null) {
      return updateIngredient(
        id: id,
        name: name,
        quantity: quantity,
        unit: unit,
      );
    }

    if (_isLoading || hasError) {
      return _rejectOperation('Please reload your ingredients before editing.');
    }

    final original = getIngredientById(id);

    if (original == null) {
      return _rejectOperation('The selected ingredient no longer exists.');
    }

    if (original.version != expectedVersion) {
      return _rejectOperation(
        'This ingredient has changed. '
        'Open it again before editing.',
      );
    }

    final validationError =
        validateName(name, excludeId: id) ??
        validateQuantity(quantity.toString()) ??
        validateUnit(unit);

    if (validationError != null) {
      return _rejectOperation(validationError);
    }

    final updated = _buildUpdatedIngredient(
      original: original,
      name: name,
      quantity: quantity,
      unit: unit,
    );

    if (!_isValidIngredient(updated, excludeId: id)) {
      return _rejectOperation('Invalid ingredient details.');
    }

    return _executeOperation(
      () => service.updateIngredient(
        userId,
        updated,
        expectedVersion: expectedVersion,
      ),
    );
  }

  Future<bool> removeIngredient(String id) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _ingredientService;
    final userId = _userId;

    if (service == null || userId == null) {
      return deleteIngredient(id);
    }

    if (_isLoading || hasError) {
      return _rejectOperation(
        'Please reload your ingredients before deleting.',
      );
    }

    if (getIngredientById(id) == null) {
      return _rejectOperation('The selected ingredient no longer exists.');
    }

    return _executeOperation(() => service.deleteIngredient(userId, id));
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscriptionVersion++;

    unawaited(_subscription?.cancel());

    super.dispose();
  }
}
