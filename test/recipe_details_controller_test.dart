import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/recipe_details_controller.dart';
import 'package:smart_cook/core/data/sample_recipes.dart';
import 'package:smart_cook/models/recipe_model.dart';

void main() {
  late RecipeModel recipe;
  late RecipeDetailsController controller;

  RecipeModel createRecipeWithServings(int servings) {
    return RecipeModel(
      id: recipe.id,
      name: recipe.name,
      description: recipe.description,
      category: recipe.category,
      difficulty: recipe.difficulty,
      prepTime: recipe.prepTime,
      cookTime: recipe.cookTime,
      servings: servings,
      imagePath: recipe.imagePath,
      ingredients: recipe.ingredients,
      instructions: recipe.instructions,
      source: recipe.source,
    );
  }

  setUp(() {
    recipe = SampleRecipes.featuredRecipes.first;
    controller = RecipeDetailsController(recipe: recipe);
  });

  tearDown(() {
    controller.dispose();
  });

  group('Recipe Details Controller Tests', () {
    test('UT02.1 - Returns the selected recipe', () {
      expect(controller.recipe, same(recipe));
    });

    test('UT02.2 - Returns the original serving size', () {
      expect(controller.originalServings, 2);
    });

    test('UT02.3 - Initializes current servings correctly', () {
      expect(controller.currentServings, 2);
    });

    test('UT02.4 - Initial serving size is unchanged', () {
      expect(controller.isServingSizeChanged, isFalse);
    });

    test('UT02.5 - Initial serving multiplier is one', () {
      expect(controller.servingMultiplier, 1.0);
    });

    test('UT02.6 - Initial ingredient quantities are correct', () {
      expect(
        controller.adjustedIngredients.map((item) => item.quantity),
        orderedEquals(recipe.ingredients.map((item) => item.quantity)),
      );
    });

    test('UT02.7 - Increases serving size', () {
      controller.updateServings(3);

      expect(controller.currentServings, 3);
    });

    test('UT02.8 - Decreases serving size', () {
      controller.updateServings(1);

      expect(controller.currentServings, 1);
    });

    test('UT02.9 - Detects serving size changes', () {
      controller.updateServings(4);

      expect(controller.isServingSizeChanged, isTrue);
    });

    test('UT02.10 - Calculates increased serving multiplier', () {
      controller.updateServings(3);

      expect(controller.servingMultiplier, 1.5);
    });

    test('UT02.11 - Calculates decreased serving multiplier', () {
      controller.updateServings(1);

      expect(controller.servingMultiplier, 0.5);
    });

    test('UT02.12 - Doubles ingredient quantities', () {
      controller.updateServings(4);

      for (int i = 0; i < recipe.ingredients.length; i++) {
        expect(
          controller.adjustedIngredients[i].quantity,
          closeTo(recipe.ingredients[i].quantity * 2, 0.000001),
        );
      }
    });

    test('UT02.13 - Halves ingredient quantities', () {
      controller.updateServings(1);

      for (int i = 0; i < recipe.ingredients.length; i++) {
        expect(
          controller.adjustedIngredients[i].quantity,
          closeTo(recipe.ingredients[i].quantity / 2, 0.000001),
        );
      }
    });

    test('UT02.14 - Calculates decimal ingredient quantities', () {
      controller.updateServings(3);

      final greenPeas = controller.adjustedIngredients.firstWhere(
        (item) => item.normalizedName == 'green peas',
      );

      expect(greenPeas.quantity, closeTo(0.75, 0.000001));
    });

    test('UT02.15 - Accepts minimum serving size', () {
      controller.updateServings(1);

      expect(controller.currentServings, 1);
    });

    test('UT02.16 - Accepts maximum serving size', () {
      controller.updateServings(12);

      expect(controller.currentServings, 12);
      expect(controller.servingMultiplier, 6.0);
    });

    test('UT02.17 - Rejects zero servings', () {
      controller.updateServings(0);

      expect(controller.currentServings, 2);
    });

    test('UT02.18 - Rejects negative servings', () {
      controller.updateServings(-3);

      expect(controller.currentServings, 2);
    });

    test('UT02.19 - Rejects servings above maximum', () {
      controller.updateServings(13);

      expect(controller.currentServings, 2);
    });

    test('UT02.20 - Invalid input preserves current servings', () {
      controller.updateServings(5);
      controller.updateServings(20);

      expect(controller.currentServings, 5);
    });

    test('UT02.21 - Resets to original serving size', () {
      controller.updateServings(8);
      controller.resetServings();

      expect(controller.currentServings, 2);
    });

    test('UT02.22 - Reset restores original quantities', () {
      controller.updateServings(6);
      controller.resetServings();

      expect(
        controller.adjustedIngredients.map((item) => item.quantity),
        orderedEquals(recipe.ingredients.map((item) => item.quantity)),
      );
    });

    test('UT02.23 - Reset clears serving size change state', () {
      controller.updateServings(4);
      controller.resetServings();

      expect(controller.isServingSizeChanged, isFalse);
    });

    test('UT02.24 - Manual restoration clears change state', () {
      controller.updateServings(5);
      controller.updateServings(2);

      expect(controller.isServingSizeChanged, isFalse);
    });

    test('UT02.25 - Repeated changes preserve calculation accuracy', () {
      controller.updateServings(5);
      controller.updateServings(3);
      controller.updateServings(2);

      expect(
        controller.adjustedIngredients.map((item) => item.quantity),
        orderedEquals(recipe.ingredients.map((item) => item.quantity)),
      );
    });

    test('UT02.26 - Original recipe servings remain unchanged', () {
      controller.updateServings(10);

      expect(recipe.servings, 2);
      expect(controller.originalServings, 2);
    });

    test('UT02.27 - Original ingredient quantities remain unchanged', () {
      final originalQuantities = recipe.ingredients
          .map((item) => item.quantity)
          .toList();

      controller.updateServings(8);

      final adjustedIngredients = controller.adjustedIngredients;

      expect(
        recipe.ingredients.map((item) => item.quantity),
        orderedEquals(originalQuantities),
      );

      expect(
        adjustedIngredients.first.quantity,
        closeTo(originalQuantities.first * 4, 0.000001),
      );
    });

    test('UT02.28 - Ingredient names and units remain unchanged', () {
      controller.updateServings(4);

      for (int i = 0; i < recipe.ingredients.length; i++) {
        final original = recipe.ingredients[i];
        final adjusted = controller.adjustedIngredients[i];

        expect(adjusted.name, original.name);
        expect(adjusted.normalizedName, original.normalizedName);
        expect(adjusted.unit, original.unit);
      }
    });

    test('UT02.29 - Ingredient count remains unchanged', () {
      controller.updateServings(6);

      expect(controller.adjustedIngredients.length, recipe.ingredients.length);
    });

    test('UT02.30 - Adjusted ingredient list is unmodifiable', () {
      expect(
        () => controller.adjustedIngredients.clear(),
        throwsUnsupportedError,
      );
    });

    test('UT02.31 - Notifies listeners after valid changes', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateServings(4);

      expect(notifications, 1);
    });

    test('UT02.32 - Does not notify for unchanged servings', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateServings(2);

      expect(notifications, 0);
    });

    test('UT02.33 - Does not notify for invalid servings', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateServings(0);
      controller.updateServings(-1);
      controller.updateServings(13);

      expect(notifications, 0);
    });

    test('UT02.34 - Notifies listeners when resetting changes', () {
      controller.updateServings(4);

      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.resetServings();

      expect(notifications, 1);
    });

    test('UT02.35 - Does not notify when reset is unnecessary', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.resetServings();

      expect(notifications, 0);
    });

    test('UT02.36 - Controller instances maintain independent state', () {
      final secondController = RecipeDetailsController(recipe: recipe);
      addTearDown(secondController.dispose);

      controller.updateServings(6);

      expect(controller.currentServings, 6);
      expect(secondController.currentServings, 2);
    });

    test('UT02.37 - Cooking times remain unchanged', () {
      final originalPrepTime = recipe.prepTime;
      final originalCookTime = recipe.cookTime;
      final originalTotalTime = recipe.totalTime;

      controller.updateServings(8);

      expect(controller.recipe.prepTime, originalPrepTime);
      expect(controller.recipe.cookTime, originalCookTime);
      expect(controller.recipe.totalTime, originalTotalTime);
    });

    test('UT02.38 - Cooking instructions remain unchanged', () {
      final originalInstructions = List<String>.of(recipe.instructions);

      controller.updateServings(6);

      expect(
        controller.recipe.instructions,
        orderedEquals(originalInstructions),
      );
    });

    test('UT02.39 - Rejects invalid original serving size of zero', () {
      expect(
        () => RecipeDetailsController(recipe: createRecipeWithServings(0)),
        throwsArgumentError,
      );
    });

    test('UT02.40 - Rejects original servings above maximum', () {
      expect(
        () => RecipeDetailsController(recipe: createRecipeWithServings(13)),
        throwsArgumentError,
      );
    });

    test('UT02.41 - Accepts minimum original serving size', () {
      final minimumController = RecipeDetailsController(
        recipe: createRecipeWithServings(1),
      );
      addTearDown(minimumController.dispose);

      expect(minimumController.originalServings, 1);
      expect(minimumController.currentServings, 1);
      expect(minimumController.servingMultiplier, 1.0);
    });

    test('UT02.42 - Accepts maximum original serving size', () {
      final maximumController = RecipeDetailsController(
        recipe: createRecipeWithServings(12),
      );
      addTearDown(maximumController.dispose);

      expect(maximumController.originalServings, 12);
      expect(maximumController.currentServings, 12);
      expect(maximumController.servingMultiplier, 1.0);
    });
  });
}
