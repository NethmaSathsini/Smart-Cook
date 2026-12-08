import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/utils/ingredient_matching_algorithm.dart';

RecipeModel createRecipe({
  String id = 'recipe_001',
  String name = 'Test Recipe',
  String source = 'default',
  List<String> ingredients = const [],
  double quantity = 1.0,
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'Recipe used for algorithm testing.',
    category: 'Breakfast',
    difficulty: 'Easy',
    prepTime: 5,
    cookTime: 10,
    servings: 2,
    imagePath: '',
    ingredients: ingredients.map((ingredient) {
      return RecipeIngredientModel(
        name: ingredient,
        normalizedName: IngredientModel.normalizeName(ingredient),
        quantity: quantity,
        unit: 'g',
      );
    }).toList(),
    instructions: ['Prepare the ingredients.'],
    source: source,
    ownerId: source == 'personal' ? 'test_user' : null,
  );
}

void main() {
  group('Ingredient Matching Tests', () {
    test('IMA01 - Matches exact ingredient names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: ['Rice', 'Salt'],
      );

      expect(result.matchedIngredients, ['Rice', 'Salt']);
      expect(result.missingIngredients, isEmpty);
      expect(result.matchPercentage, 100);
    });

    test('IMA02 - Matches ingredients regardless of case', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: ['RICE', 'salt'],
      );

      expect(result.matchPercentage, 100);
    });

    test('IMA03 - Ignores leading and trailing whitespace', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice']),
        availableIngredients: ['  Rice  '],
      );

      expect(result.matchPercentage, 100);
    });

    test('IMA04 - Normalizes repeated internal whitespace', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Green Peas']),
        availableIngredients: ['green   peas'],
      );

      expect(result.matchPercentage, 100);
    });

    test('IMA05 - Normalizes required ingredient names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['  Green   Peas  ']),
        availableIngredients: ['green peas'],
      );

      expect(result.matchPercentage, 100);
    });

    test('IMA06 - Handles mixed case and whitespace', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Black Pepper']),
        availableIngredients: ['  BLACK   PEPPER  '],
      );

      expect(result.matchPercentage, 100);
    });

    test('IMA07 - Ignores unrelated available ingredients', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: ['Rice', 'Banana', 'Apple'],
      );

      expect(result.matchedIngredients, ['Rice']);
      expect(result.missingIngredients, ['Salt']);
      expect(result.matchPercentage, 50);
    });

    test('IMA08 - Does not match different ingredient names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Cooked Rice']),
        availableIngredients: ['Rice'],
      );

      expect(result.hasMatch, isFalse);
      expect(result.matchPercentage, 0);
    });

    test('IMA09 - Does not match partial ingredient names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Black Pepper']),
        availableIngredients: ['Pepper'],
      );

      expect(result.hasMatch, isFalse);
    });

    test('IMA10 - Does not automatically match synonyms', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Eggplant']),
        availableIngredients: ['Aubergine'],
      );

      expect(result.hasMatch, isFalse);
    });
  });

  group('Duplicate and Invalid Ingredient Tests', () {
    test('IMA11 - Ignores duplicate available ingredients', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: ['Rice', 'Rice', 'Rice'],
      );

      expect(result.matchedCount, 1);
      expect(result.matchPercentage, 50);
    });

    test('IMA12 - Ignores normalized available duplicates', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: ['Rice', 'RICE', ' rice '],
      );

      expect(result.matchedCount, 1);
    });

    test('IMA13 - Ignores duplicate required ingredients', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Rice', 'Salt']),
        availableIngredients: ['Rice'],
      );

      expect(result.totalIngredients, 2);
      expect(result.matchPercentage, 50);
    });

    test('IMA14 - Ignores normalized required duplicates', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'RICE', ' rice ', 'Salt']),
        availableIngredients: ['Rice'],
      );

      expect(result.totalIngredients, 2);
      expect(result.matchedCount, 1);
    });

    test('IMA15 - Preserves first required ingredient display name', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'RICE', 'rice']),
        availableIngredients: ['rice'],
      );

      expect(result.matchedIngredients, ['Rice']);
    });

    test('IMA16 - Trims required ingredient display names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['  Rice  ']),
        availableIngredients: ['Rice'],
      );

      expect(result.matchedIngredients, ['Rice']);
    });

    test('IMA17 - Ignores empty available ingredient names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice']),
        availableIngredients: ['', 'Rice'],
      );

      expect(result.matchPercentage, 100);
    });

    test('IMA18 - Ignores whitespace-only available names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice']),
        availableIngredients: ['   ', '\t', 'Rice'],
      );

      expect(result.matchedCount, 1);
    });

    test('IMA19 - Ignores empty required ingredient names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['', 'Rice']),
        availableIngredients: ['Rice'],
      );

      expect(result.totalIngredients, 1);
      expect(result.matchPercentage, 100);
    });

    test('IMA20 - Ignores whitespace-only required names', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['   ', '\t', 'Rice']),
        availableIngredients: ['Rice'],
      );

      expect(result.totalIngredients, 1);
      expect(result.matchPercentage, 100);
    });
  });

  group('Match Calculation Tests', () {
    test('IMA21 - Calculates a full match', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Oil', 'Salt']),
        availableIngredients: ['Rice', 'Oil', 'Salt'],
      );

      expect(result.isFullMatch, isTrue);
      expect(result.matchLevel, 'Full Match');
    });

    test('IMA22 - Calculates an 80 percent match', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(
          ingredients: ['Rice', 'Carrot', 'Oil', 'Salt', 'Egg'],
        ),
        availableIngredients: ['Rice', 'Carrot', 'Oil', 'Salt'],
      );

      expect(result.matchPercentage, 80);
      expect(result.matchLevel, 'High Match');
      expect(result.missingIngredients, ['Egg']);
    });

    test('IMA23 - Calculates a 50 percent match', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Carrot', 'Oil', 'Salt']),
        availableIngredients: ['Rice', 'Oil'],
      );

      expect(result.matchPercentage, 50);
      expect(result.matchLevel, 'Medium Match');
    });

    test('IMA24 - Calculates a 40 percent match', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(
          ingredients: ['Rice', 'Carrot', 'Oil', 'Salt', 'Egg'],
        ),
        availableIngredients: ['Oil', 'Salt'],
      );

      expect(result.matchPercentage, 40);
      expect(result.matchLevel, 'Low Match');
    });

    test('IMA25 - Floors repeating percentages correctly', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Egg', 'Oil', 'Salt']),
        availableIngredients: ['Oil', 'Salt'],
      );

      expect(result.matchPercentage, 66);
      expect(result.matchLevel, 'Medium Match');
    });

    test('IMA26 - Handles recipes without matching ingredients', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: ['Banana'],
      );

      expect(result.matchedIngredients, isEmpty);
      expect(result.missingIngredients, ['Rice', 'Salt']);
      expect(result.matchPercentage, 0);
      expect(result.matchLevel, 'No Match');
    });

    test('IMA27 - Handles empty available ingredients', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt']),
        availableIngredients: [],
      );

      expect(result.matchedCount, 0);
      expect(result.missingCount, 2);
      expect(result.matchPercentage, 0);
    });

    test('IMA28 - Handles recipes without required ingredients', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(),
        availableIngredients: ['Rice'],
      );

      expect(result.totalIngredients, 0);
      expect(result.matchPercentage, 0);
      expect(result.isFullMatch, isFalse);
    });

    test('IMA29 - Handles both ingredient lists being empty', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(),
        availableIngredients: [],
      );

      expect(result.matchRatio, 0.0);
      expect(result.hasMatch, isFalse);
    });

    test('IMA30 - Matching is independent of ingredient quantity', () {
      final first = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt'], quantity: 1.0),
        availableIngredients: ['Rice'],
      );

      final second = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Salt'], quantity: 500.0),
        availableIngredients: ['Rice'],
      );

      expect(first.matchPercentage, 50);
      expect(second.matchPercentage, first.matchPercentage);
    });

    test('IMA31 - Preserves required ingredient order', () {
      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice', 'Egg', 'Salt', 'Oil']),
        availableIngredients: ['Salt', 'Rice'],
      );

      expect(result.matchedIngredients, ['Rice', 'Salt']);
      expect(result.missingIngredients, ['Egg', 'Oil']);
    });
  });

  group('Recommendation Generation Tests', () {
    test('IMA32 - Generates recommendations for matching recipes', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(ingredients: ['Rice', 'Salt']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(results.length, 1);
      expect(results.first.matchPercentage, 50);
    });

    test('IMA33 - Excludes recipes with zero matches', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(id: 'r1', ingredients: ['Rice']),
          createRecipe(id: 'r2', ingredients: ['Banana']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(results.length, 1);
      expect(results.first.recipe.id, 'r1');
    });

    test('IMA34 - Returns empty results when no recipes match', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(ingredients: ['Rice', 'Salt']),
        ],
        availableIngredients: ['Banana'],
      );

      expect(results, isEmpty);
    });

    test('IMA35 - Handles an empty recipe collection', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [],
        availableIngredients: ['Rice'],
      );

      expect(results, isEmpty);
    });

    test('IMA36 - Handles empty available ingredients', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(ingredients: ['Rice']),
        ],
        availableIngredients: [],
      );

      expect(results, isEmpty);
    });

    test('IMA37 - Handles blank available ingredient names', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(ingredients: ['Rice']),
        ],
        availableIngredients: ['', '   ', '\t'],
      );

      expect(results, isEmpty);
    });

    test('IMA38 - Excludes recipes without required ingredients', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [createRecipe()],
        availableIngredients: ['Rice'],
      );

      expect(results, isEmpty);
    });

    test('IMA39 - Includes default and personal recipes', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(
            id: 'default_001',
            source: 'default',
            ingredients: ['Rice'],
          ),
          createRecipe(
            id: 'personal_001',
            source: 'personal',
            ingredients: ['Rice', 'Salt'],
          ),
        ],
        availableIngredients: ['Rice'],
      );

      expect(results.length, 2);
      expect(results.first.recipe.isDefault, isTrue);
      expect(results.last.recipe.isPersonal, isTrue);
    });

    test('IMA40 - Includes positive matches below one percent', () {
      final ingredients = List.generate(201, (index) => 'Ingredient $index');

      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [createRecipe(ingredients: ingredients)],
        availableIngredients: ['Ingredient 0'],
      );

      expect(results.length, 1);
      expect(results.first.matchPercentage, 0);
      expect(results.first.hasMatch, isTrue);
      expect(results.first.matchLevel, 'Low Match');
    });
  });

  group('Recommendation Ranking Tests', () {
    test('IMA41 - Sorts recipes by descending match ratio', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(id: 'low', ingredients: ['Rice', 'Egg', 'Salt']),
          createRecipe(id: 'full', ingredients: ['Rice']),
          createRecipe(id: 'medium', ingredients: ['Rice', 'Egg']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(results.map((result) => result.recipe.id).toList(), [
        'full',
        'medium',
        'low',
      ]);
    });

    test('IMA42 - Sorts equal matches alphabetically', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(
            id: 'r1',
            name: 'Vegetable Pasta',
            ingredients: ['Salt'],
          ),
          createRecipe(id: 'r2', name: 'Fried Egg', ingredients: ['Salt']),
        ],
        availableIngredients: ['Salt'],
      );

      expect(results.map((result) => result.recipe.name).toList(), [
        'Fried Egg',
        'Vegetable Pasta',
      ]);
    });

    test('IMA43 - Alphabetical ranking ignores letter case', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(id: 'r1', name: 'Banana Recipe', ingredients: ['Salt']),
          createRecipe(id: 'r2', name: 'apple Recipe', ingredients: ['Salt']),
        ],
        availableIngredients: ['Salt'],
      );

      expect(results.first.recipe.id, 'r2');
    });

    test('IMA44 - Sorts equal names and ratios by source', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(id: 'r1', source: 'personal', ingredients: ['Rice']),
          createRecipe(id: 'r2', source: 'default', ingredients: ['Rice']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(results.first.recipe.source, 'default');
      expect(results.last.recipe.source, 'personal');
    });

    test('IMA45 - Sorts equal names and sources by ID', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(id: 'r2', ingredients: ['Rice']),
          createRecipe(id: 'r1', ingredients: ['Rice']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(results.map((result) => result.recipe.id).toList(), ['r1', 'r2']);
    });

    test('IMA46 - Uses exact ratio instead of displayed percentage', () {
      final firstIngredients = List.generate(
        201,
        (index) => 'Ingredient $index',
      );

      final secondIngredients = List.generate(
        200,
        (index) => 'Ingredient $index',
      );

      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(
            id: 'lower',
            name: 'Apple Recipe',
            ingredients: firstIngredients,
          ),
          createRecipe(
            id: 'higher',
            name: 'Zebra Recipe',
            ingredients: secondIngredients,
          ),
        ],
        availableIngredients: ['Ingredient 0'],
      );

      expect(results.first.matchPercentage, 0);
      expect(results.last.matchPercentage, 0);
      expect(results.first.recipe.id, 'higher');
    });

    test('IMA47 - Produces consistent ranking for reversed input', () {
      final recipes = [
        createRecipe(id: 'r3', ingredients: ['Rice']),
        createRecipe(id: 'r1', ingredients: ['Rice']),
        createRecipe(id: 'r2', ingredients: ['Rice']),
      ];

      final first = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: recipes,
        availableIngredients: ['Rice'],
      );

      final second = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: recipes.reversed,
        availableIngredients: ['Rice'],
      );

      expect(
        first.map((result) => result.recipe.id).toList(),
        second.map((result) => result.recipe.id).toList(),
      );
    });
  });

  group('Algorithm Data Integrity Tests', () {
    test('IMA48 - Does not modify available ingredients', () {
      final available = ['Rice', 'Salt', 'Rice'];
      final original = List<String>.from(available);

      IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice']),
        availableIngredients: available,
      );

      expect(available, original);
    });

    test('IMA49 - Does not modify original recipe ingredients', () {
      final recipe = createRecipe(ingredients: ['Rice', 'RICE', 'Salt']);

      IngredientMatchingAlgorithm.matchRecipe(
        recipe: recipe,
        availableIngredients: ['Rice'],
      );

      expect(recipe.ingredients.map((ingredient) => ingredient.name).toList(), [
        'Rice',
        'RICE',
        'Salt',
      ]);
    });

    test('IMA50 - Does not reorder the original recipe collection', () {
      final recipes = [
        createRecipe(id: 'r1', ingredients: ['Rice', 'Salt']),
        createRecipe(id: 'r2', ingredients: ['Rice']),
      ];

      IngredientMatchingAlgorithm.generateRecommendations(
        recipes: recipes,
        availableIngredients: ['Rice'],
      );

      expect(recipes.map((recipe) => recipe.id).toList(), ['r1', 'r2']);
    });

    test('IMA51 - Returns an unmodifiable recommendation list', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(ingredients: ['Rice']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(() => results.add(results.first), throwsUnsupportedError);
    });

    test('IMA52 - Prevents removal from recommendation results', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [
          createRecipe(ingredients: ['Rice']),
        ],
        availableIngredients: ['Rice'],
      );

      expect(() => results.removeAt(0), throwsUnsupportedError);
    });

    test('IMA53 - Returns an unmodifiable empty result list', () {
      final results = IngredientMatchingAlgorithm.generateRecommendations(
        recipes: [],
        availableIngredients: [],
      );

      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: createRecipe(ingredients: ['Rice']),
        availableIngredients: ['Rice'],
      );

      expect(() => results.add(result), throwsUnsupportedError);
    });

    test('IMA54 - Retains the original recipe reference', () {
      final recipe = createRecipe(ingredients: ['Rice']);

      final result = IngredientMatchingAlgorithm.matchRecipe(
        recipe: recipe,
        availableIngredients: ['Rice'],
      );

      expect(result.recipe, same(recipe));
    });
  });
}
