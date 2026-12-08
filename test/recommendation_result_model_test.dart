import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recommendation_result_model.dart';

RecipeModel createRecipe({String source = 'default'}) {
  return RecipeModel(
    id: 'recipe_001',
    name: 'Test Recipe',
    description: 'Recipe used for recommendation testing.',
    category: 'Breakfast',
    difficulty: 'Easy',
    prepTime: 5,
    cookTime: 10,
    servings: 2,
    imagePath: '',
    ingredients: [],
    instructions: ['Prepare the ingredients.'],
    source: source,
    ownerId: source == 'personal' ? 'test_user' : null,
  );
}

RecommendationResultModel createResult(int matched, int missing) {
  return RecommendationResultModel(
    recipe: createRecipe(),
    matchedIngredients: List.generate(
      matched,
      (index) => 'Matched Ingredient ${index + 1}',
    ),
    missingIngredients: List.generate(
      missing,
      (index) => 'Missing Ingredient ${index + 1}',
    ),
  );
}

void main() {
  group('Recommendation Result Model Initialization Tests', () {
    test('RRM01 - Stores the supplied recipe', () {
      final recipe = createRecipe();

      final result = RecommendationResultModel(
        recipe: recipe,
        matchedIngredients: ['Rice'],
        missingIngredients: ['Carrot'],
      );

      expect(result.recipe, same(recipe));
    });

    test('RRM02 - Stores matched ingredients', () {
      final result = RecommendationResultModel(
        recipe: createRecipe(),
        matchedIngredients: ['Rice', 'Oil'],
        missingIngredients: ['Carrot'],
      );

      expect(result.matchedIngredients, ['Rice', 'Oil']);
    });

    test('RRM03 - Stores missing ingredients', () {
      final result = RecommendationResultModel(
        recipe: createRecipe(),
        matchedIngredients: ['Rice'],
        missingIngredients: ['Carrot', 'Salt'],
      );

      expect(result.missingIngredients, ['Carrot', 'Salt']);
    });

    test('RRM04 - Supports default recipes', () {
      final result = createResult(2, 1);

      expect(result.recipe.isDefault, isTrue);
      expect(result.recipe.isPersonal, isFalse);
    });

    test('RRM05 - Supports personal recipes', () {
      final result = RecommendationResultModel(
        recipe: createRecipe(source: 'personal'),
        matchedIngredients: ['Egg'],
        missingIngredients: ['Oil'],
      );

      expect(result.recipe.isPersonal, isTrue);
      expect(result.recipe.ownerId, 'test_user');
    });
  });

  group('Recommendation Result Ingredient Count Tests', () {
    test('RRM06 - Calculates matched ingredient count', () {
      expect(createResult(4, 2).matchedCount, 4);
    });

    test('RRM07 - Calculates missing ingredient count', () {
      expect(createResult(4, 2).missingCount, 2);
    });

    test('RRM08 - Calculates total ingredient count', () {
      expect(createResult(4, 2).totalIngredients, 6);
    });

    test('RRM09 - Handles zero matched ingredients', () {
      expect(createResult(0, 5).matchedCount, 0);
    });

    test('RRM10 - Handles zero missing ingredients', () {
      expect(createResult(5, 0).missingCount, 0);
    });

    test('RRM11 - Handles empty ingredient lists', () {
      final result = createResult(0, 0);

      expect(result.matchedCount, 0);
      expect(result.missingCount, 0);
      expect(result.totalIngredients, 0);
    });
  });

  group('Recommendation Result Match Ratio Tests', () {
    test('RRM12 - Calculates full match ratio', () {
      expect(createResult(5, 0).matchRatio, 1.0);
    });

    test('RRM13 - Calculates partial match ratio', () {
      expect(createResult(4, 1).matchRatio, closeTo(0.8, 0.0001));
    });

    test('RRM14 - Calculates half match ratio', () {
      expect(createResult(3, 3).matchRatio, 0.5);
    });

    test('RRM15 - Calculates repeating decimal ratio', () {
      expect(createResult(2, 1).matchRatio, closeTo(2 / 3, 0.0001));
    });

    test('RRM16 - Returns zero ratio for no matches', () {
      expect(createResult(0, 5).matchRatio, 0.0);
    });

    test('RRM17 - Prevents division by zero', () {
      expect(createResult(0, 0).matchRatio, 0.0);
    });
  });

  group('Recommendation Result Percentage Tests', () {
    test('RRM18 - Calculates 100 percent match', () {
      expect(createResult(5, 0).matchPercentage, 100);
    });

    test('RRM19 - Calculates 80 percent match', () {
      expect(createResult(4, 1).matchPercentage, 80);
    });

    test('RRM20 - Calculates 75 percent match', () {
      expect(createResult(3, 1).matchPercentage, 75);
    });

    test('RRM21 - Calculates 50 percent match', () {
      expect(createResult(3, 3).matchPercentage, 50);
    });

    test('RRM22 - Calculates 40 percent match', () {
      expect(createResult(2, 3).matchPercentage, 40);
    });

    test('RRM23 - Floors repeating percentage to 66', () {
      expect(createResult(2, 1).matchPercentage, 66);
    });

    test('RRM24 - Floors repeating percentage to 33', () {
      expect(createResult(2, 4).matchPercentage, 33);
    });

    test('RRM25 - Calculates exact integer percentage', () {
      expect(createResult(29, 21).matchPercentage, 58);
    });

    test('RRM26 - Returns zero percentage for no matches', () {
      expect(createResult(0, 5).matchPercentage, 0);
    });

    test('RRM27 - Returns zero percentage for empty lists', () {
      expect(createResult(0, 0).matchPercentage, 0);
    });
  });

  group('Recommendation Result Match Status Tests', () {
    test('RRM28 - Identifies full match', () {
      expect(createResult(5, 0).isFullMatch, isTrue);
    });

    test('RRM29 - Rejects partial match as full match', () {
      expect(createResult(4, 1).isFullMatch, isFalse);
    });

    test('RRM30 - Rejects empty ingredients as full match', () {
      expect(createResult(0, 0).isFullMatch, isFalse);
    });

    test('RRM31 - Identifies available matches', () {
      expect(createResult(1, 5).hasMatch, isTrue);
    });

    test('RRM32 - Identifies no matches', () {
      expect(createResult(0, 5).hasMatch, isFalse);
    });

    test('RRM33 - Identifies empty ingredient state', () {
      expect(createResult(0, 0).hasMatch, isFalse);
    });

    test('RRM34 - Identifies positive match below one percent', () {
      final result = createResult(1, 200);

      expect(result.matchPercentage, 0);
      expect(result.hasMatch, isTrue);
      expect(result.isFullMatch, isFalse);
      expect(result.matchLevel, 'Low Match');
    });
  });

  group('Recommendation Result Match Level Boundary Tests', () {
    test('RRM35 - Classifies 100 percent as Full Match', () {
      expect(createResult(100, 0).matchLevel, 'Full Match');
    });

    test('RRM36 - Classifies 99 percent as High Match', () {
      expect(createResult(99, 1).matchLevel, 'High Match');
    });

    test('RRM37 - Classifies 80 percent as High Match', () {
      expect(createResult(80, 20).matchLevel, 'High Match');
    });

    test('RRM38 - Classifies 79 percent as Medium Match', () {
      expect(createResult(79, 21).matchLevel, 'Medium Match');
    });

    test('RRM39 - Classifies 50 percent as Medium Match', () {
      expect(createResult(50, 50).matchLevel, 'Medium Match');
    });

    test('RRM40 - Classifies 49 percent as Low Match', () {
      expect(createResult(49, 51).matchLevel, 'Low Match');
    });

    test('RRM41 - Classifies 1 percent as Low Match', () {
      expect(createResult(1, 99).matchLevel, 'Low Match');
    });

    test('RRM42 - Classifies zero matches as No Match', () {
      expect(createResult(0, 100).matchLevel, 'No Match');
    });

    test('RRM43 - Classifies empty lists as No Match', () {
      expect(createResult(0, 0).matchLevel, 'No Match');
    });

    test('RRM44 - Does not round partial match to full match', () {
      final result = createResult(999, 1);

      expect(result.matchPercentage, 99);
      expect(result.isFullMatch, isFalse);
      expect(result.matchLevel, 'High Match');
    });
  });

  group('Recommendation Result Immutability Tests', () {
    test('RRM45 - Prevents modification of matched ingredients', () {
      final result = createResult(2, 1);

      expect(
        () => result.matchedIngredients.add('New Ingredient'),
        throwsUnsupportedError,
      );
    });

    test('RRM46 - Prevents modification of missing ingredients', () {
      final result = createResult(2, 1);

      expect(
        () => result.missingIngredients.add('New Ingredient'),
        throwsUnsupportedError,
      );
    });

    test('RRM47 - Prevents removal of matched ingredients', () {
      final result = createResult(2, 1);

      expect(
        () => result.matchedIngredients.removeAt(0),
        throwsUnsupportedError,
      );
    });

    test('RRM48 - Prevents replacement of missing ingredients', () {
      final result = createResult(2, 1);

      expect(
        () => result.missingIngredients[0] = 'Changed Ingredient',
        throwsUnsupportedError,
      );
    });

    test('RRM49 - Protects matched ingredients from external changes', () {
      final matched = ['Rice', 'Oil'];

      final result = RecommendationResultModel(
        recipe: createRecipe(),
        matchedIngredients: matched,
        missingIngredients: ['Salt'],
      );

      matched.add('Carrot');

      expect(result.matchedIngredients, ['Rice', 'Oil']);
      expect(result.matchedCount, 2);
    });

    test('RRM50 - Protects missing ingredients from external changes', () {
      final missing = ['Carrot', 'Salt'];

      final result = RecommendationResultModel(
        recipe: createRecipe(),
        matchedIngredients: ['Rice'],
        missingIngredients: missing,
      );

      missing.clear();

      expect(result.missingIngredients, ['Carrot', 'Salt']);
      expect(result.missingCount, 2);
    });
  });
}
