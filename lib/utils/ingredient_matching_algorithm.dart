import '../models/ingredient_model.dart';
import '../models/recipe_model.dart';
import '../models/recommendation_result_model.dart';

class IngredientMatchingAlgorithm {
  IngredientMatchingAlgorithm._();

  static RecommendationResultModel matchRecipe({
    required RecipeModel recipe,
    required Iterable<String> availableIngredients,
  }) {
    final normalizedAvailableIngredients = availableIngredients
        .map(IngredientModel.normalizeName)
        .where((name) => name.isNotEmpty)
        .toSet();

    final requiredIngredients = <String, String>{};

    for (final ingredient in recipe.ingredients) {
      final normalizedName = IngredientModel.normalizeName(ingredient.name);

      if (normalizedName.isEmpty) {
        continue;
      }

      requiredIngredients.putIfAbsent(
        normalizedName,
        () => ingredient.name.trim(),
      );
    }

    final matchedIngredients = <String>[];
    final missingIngredients = <String>[];

    for (final entry in requiredIngredients.entries) {
      if (normalizedAvailableIngredients.contains(entry.key)) {
        matchedIngredients.add(entry.value);
      } else {
        missingIngredients.add(entry.value);
      }
    }

    return RecommendationResultModel(
      recipe: recipe,
      matchedIngredients: matchedIngredients,
      missingIngredients: missingIngredients,
    );
  }

  static List<RecommendationResultModel> generateRecommendations({
    required Iterable<RecipeModel> recipes,
    required Iterable<String> availableIngredients,
  }) {
    final availableNames = availableIngredients
        .map(IngredientModel.normalizeName)
        .where((name) => name.isNotEmpty)
        .toSet();

    if (availableNames.isEmpty) {
      return const [];
    }

    final results = <RecommendationResultModel>[];

    for (final recipe in recipes) {
      final result = matchRecipe(
        recipe: recipe,
        availableIngredients: availableNames,
      );

      if (result.hasMatch) {
        results.add(result);
      }
    }

    results.sort((first, second) {
      final matchComparison = second.matchRatio.compareTo(first.matchRatio);

      if (matchComparison != 0) {
        return matchComparison;
      }

      final nameComparison = first.recipe.name.toLowerCase().compareTo(
        second.recipe.name.toLowerCase(),
      );

      if (nameComparison != 0) {
        return nameComparison;
      }

      final sourceComparison = first.recipe.source.compareTo(
        second.recipe.source,
      );

      if (sourceComparison != 0) {
        return sourceComparison;
      }

      return first.recipe.id.compareTo(second.recipe.id);
    });

    return List.unmodifiable(results);
  }
}
