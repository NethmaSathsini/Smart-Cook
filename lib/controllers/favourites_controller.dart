import 'dart:async';

import 'sync_controller.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/favourite_model.dart';
import '../models/recipe_model.dart';
import '../services/favourite_service.dart';

class FavouritesController extends ChangeNotifier {
  final Map<String, FavouriteModel> _favourites = {};
  final FavouriteService? _favouriteService;
  final String? _userId;
  final SyncController? syncController;
  bool lastWritePending = false;

  StreamSubscription<List<FavouriteModel>>? _subscription;

  String _searchQuery = '';
  String? _errorMessage;
  String? _operationError;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isDisposed = false;

  int _subscriptionVersion = 0;

  FavouritesController({
    Iterable<FavouriteModel> initialFavourites = const [],
    FavouriteService? favouriteService,
    String? userId,
    this.syncController,
  }) : _favouriteService = favouriteService,
       _userId = userId {
    if (favouriteService != null &&
        (userId == null || userId.trim().isEmpty || userId.contains('/'))) {
      throw ArgumentError('Authenticated user ID is required.');
    }

    for (final favourite in initialFavourites) {
      _favourites.putIfAbsent(favourite.id, () => favourite);
    }

    if (_favouriteService != null) {
      unawaited(loadFavourites());
    }
  }

  List<FavouriteModel> get favourites => List.unmodifiable(_favourites.values);

  String get searchQuery => _searchQuery;

  String? get userId => _userId;

  String? get errorMessage => _errorMessage;

  String? get operationError => _operationError;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasError => _errorMessage != null;

  bool get isBackendEnabled => _favouriteService != null;

  int get favouriteCount => _favourites.length;

  bool get hasFavourites => _favourites.isNotEmpty;

  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;

  bool get canModify => !_isDisposed && !_isLoading && !_isSaving && !hasError;

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadFavourites() async {
    final service = _favouriteService;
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
          .watchFavourites(userId)
          .listen(
            (favourites) {
              if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
                return;
              }

              _favourites
                ..clear()
                ..addEntries(
                  favourites.map(
                    (favourite) => MapEntry(favourite.id, favourite),
                  ),
                );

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
                  'Unable to load your favourites. Please try again.';

              _notifySafely();
            },
          );
    } catch (_) {
      if (_isDisposed || subscriptionVersion != _subscriptionVersion) {
        return;
      }

      _isLoading = false;
      _errorMessage = 'Unable to load your favourites. Please try again.';

      _notifySafely();
    }
  }

  Future<void> retry() => loadFavourites();

  bool _isValidRecipeReference({
    required String recipeId,
    required String recipeSource,
  }) {
    return recipeId.trim().isNotEmpty &&
        !recipeId.contains('/') &&
        (recipeSource == 'default' || recipeSource == 'personal');
  }

  bool isFavourite({required String recipeId, required String recipeSource}) {
    final id = FavouriteModel.generateId(
      recipeId: recipeId,
      recipeSource: recipeSource,
    );

    return _favourites.containsKey(id);
  }

  bool isRecipeFavourite(RecipeModel recipe) {
    return isFavourite(recipeId: recipe.id, recipeSource: recipe.source);
  }

  bool addFavourite(RecipeModel recipe) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    if (!_isValidRecipeReference(
      recipeId: recipe.id,
      recipeSource: recipe.source,
    )) {
      return false;
    }

    if (isRecipeFavourite(recipe)) {
      return false;
    }

    final favourite = FavouriteModel(
      recipeId: recipe.id,
      recipeSource: recipe.source,
      createdAt: DateTime.now(),
    );

    _favourites[favourite.id] = favourite;

    _notifySafely();

    return true;
  }

  bool removeFavourite({
    required String recipeId,
    required String recipeSource,
  }) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    final id = FavouriteModel.generateId(
      recipeId: recipeId,
      recipeSource: recipeSource,
    );

    final removedFavourite = _favourites.remove(id);

    if (removedFavourite == null) {
      return false;
    }

    _notifySafely();

    return true;
  }

  bool toggleFavourite(RecipeModel recipe) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    if (isRecipeFavourite(recipe)) {
      return removeFavourite(recipeId: recipe.id, recipeSource: recipe.source);
    }

    return addFavourite(recipe);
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
          return 'You do not have permission to perform this action.';

        case 'unavailable':
          return 'Unable to connect to the database. '
              'Please try again.';

        case 'unauthenticated':
          return 'Please log in again.';

        case 'not-found':
          return 'The selected record no longer exists.';

        case 'aborted':
        case 'failed-precondition':
          return 'Unable to save your favourites. '
              'Please refresh and try again.';

        default:
          return 'Unable to complete the operation. '
              'Please try again.';
      }
    }

    if (error is ArgumentError) {
      return 'Invalid recipe information.';
    }

    return 'Something went wrong. Please try again.';
  }

  Future<bool> _executeOperation(Future<void> Function() operation) async {
    if (!canModify) {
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

  Future<bool> saveFavourite(RecipeModel recipe) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _favouriteService;
    final userId = _userId;

    if (service == null || userId == null) {
      return addFavourite(recipe);
    }

    if (_isLoading || hasError) {
      return _rejectOperation(
        'Please load your favourites before making changes.',
      );
    }

    if (!_isValidRecipeReference(
      recipeId: recipe.id,
      recipeSource: recipe.source,
    )) {
      return _rejectOperation('Invalid recipe information.');
    }

    if (recipe.isPersonal && recipe.ownerId != userId) {
      return _rejectOperation(
        'You cannot save another user\'s personal recipe.',
      );
    }

    if (isRecipeFavourite(recipe)) {
      return _rejectOperation('This recipe is already in your favourites.');
    }

    final favourite = FavouriteModel(
      recipeId: recipe.id,
      recipeSource: recipe.source,
      createdAt: DateTime.now(),
    );

    return _executeOperation(
      () => syncController == null
          ? service.addFavourite(userId, favourite)
          : service.queueFavourite(userId, favourite),
    );
  }

  Future<bool> deleteFavourite({
    required String recipeId,
    required String recipeSource,
  }) async {
    if (_isDisposed || _isSaving) {
      return false;
    }

    final service = _favouriteService;
    final userId = _userId;

    if (service == null || userId == null) {
      return removeFavourite(recipeId: recipeId, recipeSource: recipeSource);
    }

    if (_isLoading || hasError) {
      return _rejectOperation(
        'Please load your favourites before making changes.',
      );
    }

    if (!_isValidRecipeReference(
      recipeId: recipeId,
      recipeSource: recipeSource,
    )) {
      return _rejectOperation('Invalid recipe information.');
    }

    if (!isFavourite(recipeId: recipeId, recipeSource: recipeSource)) {
      return _rejectOperation('This recipe is not in your favourites.');
    }

    return _executeOperation(
      () => service.removeFavourite(
        userId: userId,
        recipeId: recipeId,
        recipeSource: recipeSource,
      ),
    );
  }

  Future<bool> toggleRecipeFavourite(RecipeModel recipe) async {
    if (!canModify) {
      return false;
    }

    if (isRecipeFavourite(recipe)) {
      return deleteFavourite(recipeId: recipe.id, recipeSource: recipe.source);
    }

    return saveFavourite(recipe);
  }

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

  List<RecipeModel> getFavouriteRecipes({
    required Iterable<RecipeModel> defaultRecipes,
    required Iterable<RecipeModel> personalRecipes,
  }) {
    final availableRecipes = <String, RecipeModel>{};

    for (final recipe in [...defaultRecipes, ...personalRecipes]) {
      final id = FavouriteModel.generateId(
        recipeId: recipe.id,
        recipeSource: recipe.source,
      );

      availableRecipes[id] = recipe;
    }

    final recipes = <RecipeModel>[];

    for (final favourite in _favourites.values) {
      final recipe = availableRecipes[favourite.id];

      if (recipe != null) {
        recipes.add(recipe);
      }
    }

    return List.unmodifiable(recipes);
  }

  List<RecipeModel> getFilteredFavouriteRecipes({
    required Iterable<RecipeModel> defaultRecipes,
    required Iterable<RecipeModel> personalRecipes,
  }) {
    final recipes = getFavouriteRecipes(
      defaultRecipes: defaultRecipes,
      personalRecipes: personalRecipes,
    );

    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return recipes;
    }

    return List.unmodifiable(
      recipes.where((recipe) => recipe.name.toLowerCase().contains(query)),
    );
  }

  bool removePersonalRecipeFavourite(String recipeId) {
    if (isBackendEnabled || _isDisposed) {
      return false;
    }

    return removeFavourite(recipeId: recipeId, recipeSource: 'personal');
  }

  void clearFavourites() {
    if (isBackendEnabled || _isDisposed) {
      return;
    }

    if (_favourites.isEmpty && _searchQuery.isEmpty) {
      return;
    }

    _favourites.clear();
    _searchQuery = '';

    _notifySafely();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscriptionVersion++;

    unawaited(_subscription?.cancel());

    super.dispose();
  }
}
