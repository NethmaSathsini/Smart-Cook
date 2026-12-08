import 'package:flutter/foundation.dart';

import '../models/favourite_model.dart';
import '../models/recipe_model.dart';

class FavouritesController extends ChangeNotifier {
  final Map<String, FavouriteModel> _favourites = {};
  String _searchQuery = '';

  FavouritesController({
    Iterable<FavouriteModel> initialFavourites = const [],
  }) {
    for (final favourite in initialFavourites) {
      _favourites.putIfAbsent(favourite.id, () => favourite);
    }
  }

  List<FavouriteModel> get favourites => List.unmodifiable(_favourites.values);

  String get searchQuery => _searchQuery;

  int get favouriteCount => _favourites.length;

  bool get hasFavourites => _favourites.isNotEmpty;

  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;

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
    if (recipe.id.trim().isEmpty ||
        (recipe.source != 'default' && recipe.source != 'personal')) {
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

    notifyListeners();

    return true;
  }

  bool removeFavourite({
    required String recipeId,
    required String recipeSource,
  }) {
    final id = FavouriteModel.generateId(
      recipeId: recipeId,
      recipeSource: recipeSource,
    );

    final removedFavourite = _favourites.remove(id);

    if (removedFavourite == null) {
      return false;
    }

    notifyListeners();

    return true;
  }

  bool toggleFavourite(RecipeModel recipe) {
    if (isRecipeFavourite(recipe)) {
      return removeFavourite(recipeId: recipe.id, recipeSource: recipe.source);
    }

    return addFavourite(recipe);
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }

    _searchQuery = query;

    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) {
      return;
    }

    _searchQuery = '';

    notifyListeners();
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
    return removeFavourite(recipeId: recipeId, recipeSource: 'personal');
  }

  void clearFavourites() {
    if (_favourites.isEmpty && _searchQuery.isEmpty) {
      return;
    }

    _favourites.clear();
    _searchQuery = '';

    notifyListeners();
  }
}
