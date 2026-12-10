import 'package:flutter/foundation.dart';

import '../models/ingredient_model.dart';
import 'ingredients_controller.dart';
import 'recipe_collection_controller.dart';
import 'my_recipes_controller.dart';
import '../models/recipe_model.dart';
import '../models/recommendation_result_model.dart';
import '../utils/ingredient_matching_algorithm.dart';

class RecommendationsController extends ChangeNotifier {
  static const List<String> filters = [
    'All Matches',
    'Full Match',
    'High Match',
    'Medium Match',
    'Low Match',
  ];

  Set<String> _availableIngredientNames = {};
  List<RecipeModel> _defaultRecipes = [];
  List<RecipeModel> _personalRecipes = [];
  List<RecommendationResultModel> _recommendations = [];

  final IngredientsController? ingredientsController;
  final RecipeCollectionController? recipeCollectionController;
  final MyRecipesController? myRecipesController;

  String _selectedFilter = 'All Matches';

  RecommendationsController({
    this.ingredientsController,
    this.recipeCollectionController,
    this.myRecipesController,
    Iterable<String> availableIngredientNames = const [],
    Iterable<RecipeModel> defaultRecipes = const [],
    Iterable<RecipeModel> personalRecipes = const [],
  }) {
    _setData(
      availableIngredientNames: availableIngredientNames,
      defaultRecipes: defaultRecipes,
      personalRecipes: personalRecipes,
    );

    _generateRecommendations();
    ingredientsController?.addListener(_syncSources);
    recipeCollectionController?.addListener(_syncSources);
    myRecipesController?.addListener(_syncSources);
    _syncSources();
  }

  bool get isLoading =>
      (ingredientsController?.isLoading ?? false) ||
      (recipeCollectionController?.isLoading ?? false) ||
      (myRecipesController?.isLoading ?? false);

  String? get errorMessage =>
      ingredientsController?.errorMessage ??
      recipeCollectionController?.errorMessage ??
      myRecipesController?.errorMessage;

  void _syncSources() {
    updateData(
      availableIngredientNames:
          ingredientsController?.availableIngredientNames ??
          _availableIngredientNames,
      defaultRecipes: recipeCollectionController?.recipes ?? _defaultRecipes,
      personalRecipes: myRecipesController?.recipes ?? _personalRecipes,
    );
  }

  Future<void> retry() async {
    await Future.wait<void>([
      if (ingredientsController?.hasError ?? false)
        ingredientsController!.retry(),
      if (recipeCollectionController?.hasError ?? false)
        recipeCollectionController!.retry(),
      if (myRecipesController?.hasError ?? false) myRecipesController!.retry(),
    ]);
  }

  @override
  void dispose() {
    ingredientsController?.removeListener(_syncSources);
    recipeCollectionController?.removeListener(_syncSources);
    myRecipesController?.removeListener(_syncSources);
    super.dispose();
  }

  Set<String> get availableIngredientNames =>
      Set.unmodifiable(_availableIngredientNames);

  List<RecipeModel> get defaultRecipes => List.unmodifiable(_defaultRecipes);

  List<RecipeModel> get personalRecipes => List.unmodifiable(_personalRecipes);

  List<RecommendationResultModel> get recommendations =>
      List.unmodifiable(_recommendations);

  String get selectedFilter => _selectedFilter;

  int get availableIngredientCount => _availableIngredientNames.length;

  int get totalRecipeCount => _defaultRecipes.length + _personalRecipes.length;

  int get recommendationCount => _recommendations.length;

  bool get hasIngredients => _availableIngredientNames.isNotEmpty;

  bool get hasRecipes => totalRecipeCount > 0;

  bool get hasRecommendations => _recommendations.isNotEmpty;

  bool get hasActiveFilter => _selectedFilter != 'All Matches';

  int get fullMatchCount =>
      _recommendations.where((result) => result.isFullMatch).length;

  int get highMatchCount => _recommendations
      .where((result) => result.matchLevel == 'High Match')
      .length;

  int get mediumMatchCount => _recommendations
      .where((result) => result.matchLevel == 'Medium Match')
      .length;

  int get lowMatchCount => _recommendations
      .where((result) => result.matchLevel == 'Low Match')
      .length;

  List<RecommendationResultModel> get filteredRecommendations {
    if (_selectedFilter == 'All Matches') {
      return List.unmodifiable(_recommendations);
    }

    return List.unmodifiable(
      _recommendations.where((result) => result.matchLevel == _selectedFilter),
    );
  }

  int get resultCount => filteredRecommendations.length;

  void _setData({
    required Iterable<String> availableIngredientNames,
    required Iterable<RecipeModel> defaultRecipes,
    required Iterable<RecipeModel> personalRecipes,
  }) {
    _availableIngredientNames = availableIngredientNames
        .map(IngredientModel.normalizeName)
        .where((name) => name.isNotEmpty)
        .toSet();

    _defaultRecipes = List.unmodifiable(
      defaultRecipes.where((recipe) => recipe.isDefault),
    );

    _personalRecipes = List.unmodifiable(
      personalRecipes.where((recipe) => recipe.isPersonal),
    );
  }

  void _generateRecommendations() {
    _recommendations = IngredientMatchingAlgorithm.generateRecommendations(
      recipes: [..._defaultRecipes, ..._personalRecipes],
      availableIngredients: _availableIngredientNames,
    );
  }

  void updateData({
    required Iterable<String> availableIngredientNames,
    required Iterable<RecipeModel> defaultRecipes,
    required Iterable<RecipeModel> personalRecipes,
  }) {
    _setData(
      availableIngredientNames: availableIngredientNames,
      defaultRecipes: defaultRecipes,
      personalRecipes: personalRecipes,
    );

    _generateRecommendations();
    notifyListeners();
  }

  void updateFilter(String filter) {
    if (!filters.contains(filter) || _selectedFilter == filter) {
      return;
    }

    _selectedFilter = filter;
    notifyListeners();
  }

  void clearFilter() {
    if (!hasActiveFilter) {
      return;
    }

    _selectedFilter = 'All Matches';
    notifyListeners();
  }

  void refreshRecommendations() {
    _generateRecommendations();
    notifyListeners();
  }
}
