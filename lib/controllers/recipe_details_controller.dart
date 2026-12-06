import 'package:flutter/foundation.dart';

import '../models/recipe_model.dart';
import '../models/recipe_ingredient_model.dart';

class RecipeDetailsController extends ChangeNotifier {
  static const int minServings = 1;
  static const int maxServings = 12;

  final RecipeModel _recipe;

  late int _currentServings;

  RecipeDetailsController({required RecipeModel recipe}) : _recipe = recipe {
    if (recipe.servings < minServings || recipe.servings > maxServings) {
      throw ArgumentError.value(
        recipe.servings,
        'recipe.servings',
        'Serving size must be between 1 and 12.',
      );
    }

    _currentServings = recipe.servings;
  }

  RecipeModel get recipe => _recipe;

  int get originalServings => _recipe.servings;

  int get currentServings => _currentServings;

  bool get isServingSizeChanged => _currentServings != originalServings;

  double get servingMultiplier => _currentServings / originalServings;

  List<RecipeIngredientModel> get adjustedIngredients {
    return List.unmodifiable(
      _recipe.ingredients.map(
        (ingredient) => RecipeIngredientModel(
          name: ingredient.name,
          normalizedName: ingredient.normalizedName,
          quantity: ingredient.quantity * servingMultiplier,
          unit: ingredient.unit,
        ),
      ),
    );
  }

  void updateServings(int servings) {
    if (servings < minServings || servings > maxServings) {
      return;
    }

    if (servings == _currentServings) {
      return;
    }

    _currentServings = servings;
    notifyListeners();
  }

  void resetServings() {
    updateServings(originalServings);
  }
}
