import 'recipe_model.dart';

class RecommendationResultModel {
  final RecipeModel recipe;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;

  RecommendationResultModel({
    required this.recipe,
    required List<String> matchedIngredients,
    required List<String> missingIngredients,
  }) : matchedIngredients = List.unmodifiable(matchedIngredients),
       missingIngredients = List.unmodifiable(missingIngredients);

  int get matchedCount => matchedIngredients.length;

  int get missingCount => missingIngredients.length;

  int get totalIngredients => matchedCount + missingCount;

  double get matchRatio {
    if (totalIngredients == 0) {
      return 0.0;
    }

    return matchedCount / totalIngredients;
  }

  int get matchPercentage =>
      totalIngredients == 0 ? 0 : (matchedCount * 100) ~/ totalIngredients;

  bool get isFullMatch => totalIngredients > 0 && missingCount == 0;

  bool get hasMatch => matchedCount > 0;

  String get matchLevel {
    if (isFullMatch) {
      return 'Full Match';
    }

    if (matchPercentage >= 80) {
      return 'High Match';
    }

    if (matchPercentage >= 50) {
      return 'Medium Match';
    }

    if (hasMatch) {
      return 'Low Match';
    }

    return 'No Match';
  }
}
