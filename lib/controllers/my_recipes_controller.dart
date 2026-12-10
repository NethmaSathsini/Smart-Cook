import 'dart:async';

import 'sync_controller.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/recipe_model.dart';
import '../services/recipe_service.dart';

class MyRecipesController extends ChangeNotifier {
  final List<RecipeModel> _recipes = [];
  final RecipeService? _recipeService;
  final String? _userId;
  final SyncController? syncController;
  bool lastWritePending = false;

  StreamSubscription<List<RecipeModel>>? _subscription;

  String _searchQuery = '';
  String? _errorMessage;
  String? _operationError;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isDisposed = false;

  int _subscriptionVersion = 0;

  MyRecipesController({
    List<RecipeModel> initialRecipes = const [],
    RecipeService? recipeService,
    String? userId,
    this.syncController,
  }) : _recipeService = recipeService,
       _userId = userId {
    if (recipeService != null && (userId == null || userId.trim().isEmpty)) {
      throw ArgumentError('Authenticated user ID is required.');
    }

    for (final recipe in initialRecipes) {
      if (!recipe.isPersonal || recipe.id.trim().isEmpty) {
        throw ArgumentError('Invalid personal recipe.');
      }

      if (_recipes.any((item) => item.id == recipe.id)) {
        throw ArgumentError('Duplicate recipe ID.');
      }

      if (_recipeService != null && recipe.ownerId != _userId) {
        throw ArgumentError('Invalid recipe owner.');
      }

      _recipes.add(recipe);
    }

    if (_recipeService != null) {
      unawaited(loadRecipes());
    }
  }

  List<RecipeModel> get recipes => List.unmodifiable(_recipes);

  String get searchQuery => _searchQuery;

  String? get userId => _userId;

  String? get errorMessage => _errorMessage;

  String? get operationError => _operationError;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasError => _errorMessage != null;

  bool get isBackendEnabled => _recipeService != null;

  int get recipeCount => _recipes.length;

  bool get hasRecipes => _recipes.isNotEmpty;

  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;

  List<RecipeModel> get filteredRecipes {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return List.unmodifiable(_recipes);
    }

    return List.unmodifiable(
      _recipes.where((recipe) => recipe.name.toLowerCase().contains(query)),
    );
  }

  int get resultCount => filteredRecipes.length;

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadRecipes() async {
    final service = _recipeService;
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
          .watchPersonalRecipes(userId)
          .listen(
            (recipes) {
              if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
                return;
              }

              _recipes
                ..clear()
                ..addAll(recipes);

              _isLoading = false;
              _errorMessage = null;
              _notifySafely();
            },
            onError: (Object error) {
              if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
                return;
              }

              _isLoading = false;
              _errorMessage = 'Unable to load your recipes. Please try again.';

              _notifySafely();
            },
          );
    } catch (_) {
      if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
        return;
      }

      _isLoading = false;
      _errorMessage = 'Unable to load your recipes. Please try again.';

      _notifySafely();
    }
  }

  Future<void> retry() => loadRecipes();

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

  RecipeModel? getRecipeById(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);

    if (index == -1) {
      return null;
    }

    return _recipes[index];
  }

  String generateRecipeId() {
    final service = _recipeService;
    final userId = _userId;

    if (service != null && userId != null) {
      return service.generatePersonalRecipeId(userId);
    }

    return 'personal_${DateTime.now().microsecondsSinceEpoch}';
  }

  bool addRecipe(RecipeModel recipe) {
    if (isBackendEnabled) {
      return false;
    }

    if (!recipe.isPersonal || recipe.id.trim().isEmpty) {
      return false;
    }

    if (getRecipeById(recipe.id) != null) {
      return false;
    }

    _recipes.add(recipe);
    _notifySafely();

    return true;
  }

  bool updateRecipe(RecipeModel recipe) {
    if (isBackendEnabled) {
      return false;
    }

    if (!recipe.isPersonal || recipe.id.trim().isEmpty) {
      return false;
    }

    final index = _recipes.indexWhere((item) => item.id == recipe.id);

    if (index == -1) {
      return false;
    }

    if (_recipes[index].ownerId != recipe.ownerId) {
      return false;
    }

    _recipes[index] = recipe;
    _notifySafely();

    return true;
  }

  bool deleteRecipe(String id) {
    if (isBackendEnabled) {
      return false;
    }

    final index = _recipes.indexWhere((recipe) => recipe.id == id);

    if (index == -1) {
      return false;
    }

    _recipes.removeAt(index);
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
          return 'Permission denied or recipe version changed. '
              'Refresh your recipes and try again.';

        case 'unavailable':
          return 'Unable to connect to the database. '
              'Please try again.';

        case 'not-found':
          return 'The selected recipe no longer exists.';

        case 'unauthenticated':
          return 'Please log in again.';

        case 'aborted':
        case 'failed-precondition':
          return 'The recipe could not be saved. '
              'Refresh your recipes and try again.';

        default:
          return 'Unable to complete the operation. '
              'Please try again.';
      }
    }

    if (error is ArgumentError) {
      return 'Invalid recipe details. '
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

  Future<bool> createRecipe(RecipeModel recipe) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _recipeService;
    final userId = _userId;

    if (service == null || userId == null) {
      return addRecipe(recipe);
    }

    if (!recipe.isPersonal ||
        recipe.ownerId != userId ||
        recipe.id.trim().isEmpty) {
      return _rejectOperation('Invalid personal recipe.');
    }

    if (getRecipeById(recipe.id) != null) {
      return _rejectOperation('The recipe already exists.');
    }

    return _executeOperation(
      () => service.createPersonalRecipe(userId, recipe),
    );
  }

  Future<bool> saveUpdatedRecipe(
    RecipeModel recipe, {
    required int expectedVersion,
  }) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _recipeService;
    final userId = _userId;

    if (service == null || userId == null) {
      return updateRecipe(recipe);
    }

    final existingRecipe = getRecipeById(recipe.id);

    if (existingRecipe == null) {
      return _rejectOperation('The selected recipe no longer exists.');
    }

    if (!recipe.isPersonal ||
        recipe.ownerId != userId ||
        existingRecipe.ownerId != userId) {
      return _rejectOperation('Invalid recipe owner.');
    }

    if (existingRecipe.version != expectedVersion) {
      return _rejectOperation(
        'This recipe has changed. '
        'Open it again before editing.',
      );
    }

    return _executeOperation(
      () => service.updatePersonalRecipe(
        userId,
        recipe,
        expectedVersion: expectedVersion,
      ),
    );
  }

  Future<bool> removeRecipe(String recipeId) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _recipeService;
    final userId = _userId;

    if (service == null || userId == null) {
      return deleteRecipe(recipeId);
    }

    final existingRecipe = getRecipeById(recipeId);

    if (existingRecipe == null) {
      return _rejectOperation('The selected recipe no longer exists.');
    }

    if (existingRecipe.ownerId != userId) {
      return _rejectOperation('Invalid recipe owner.');
    }

    return _executeOperation(
      () => service.deletePersonalRecipe(userId, recipeId),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscriptionVersion++;

    unawaited(_subscription?.cancel());

    super.dispose();
  }
}
