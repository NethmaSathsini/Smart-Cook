import 'package:flutter/foundation.dart';

import '../models/recipe_model.dart';

class MyRecipesController extends ChangeNotifier {
  final List<RecipeModel> _recipes = [];
  String _searchQuery = '';

  MyRecipesController({List<RecipeModel> initialRecipes = const []}) {
    for (final recipe in initialRecipes) {
      if (!recipe.isPersonal || recipe.id.trim().isEmpty) {
        throw ArgumentError('Invalid personal recipe.');
      }

      if (_recipes.any((item) => item.id == recipe.id)) {
        throw ArgumentError('Duplicate recipe ID.');
      }

      _recipes.add(recipe);
    }
  }

  List<RecipeModel> get recipes => List.unmodifiable(_recipes);

  String get searchQuery => _searchQuery;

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

  RecipeModel? getRecipeById(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);

    if (index == -1) {
      return null;
    }

    return _recipes[index];
  }

  bool addRecipe(RecipeModel recipe) {
    if (!recipe.isPersonal || recipe.id.trim().isEmpty) {
      return false;
    }

    if (getRecipeById(recipe.id) != null) {
      return false;
    }

    _recipes.add(recipe);
    notifyListeners();

    return true;
  }

  bool updateRecipe(RecipeModel recipe) {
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
    notifyListeners();

    return true;
  }

  bool deleteRecipe(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);

    if (index == -1) {
      return false;
    }

    _recipes.removeAt(index);
    notifyListeners();

    return true;
  }
}
