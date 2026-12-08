import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/recommendations_controller.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';

RecipeModel createRecipe({
  required String id,
  required String name,
  String source = 'default',
  List<String> ingredients = const [],
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'Recipe used for controller testing.',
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
        quantity: 1.0,
        unit: 'g',
      );
    }).toList(),
    instructions: ['Prepare the ingredients.'],
    source: source,
    ownerId: source == 'personal' ? 'test_user' : null,
  );
}

void main() {
  late RecipeModel fullRecipe;
  late RecipeModel highRecipe;
  late RecipeModel mediumRecipe;
  late RecipeModel lowRecipe;
  late RecipeModel noMatchRecipe;
  late RecipeModel personalRecipe;

  setUp(() {
    fullRecipe = createRecipe(
      id: 'r1',
      name: 'Full Recipe',
      ingredients: ['Rice', 'Oil'],
    );

    highRecipe = createRecipe(
      id: 'r2',
      name: 'High Recipe',
      ingredients: ['Rice', 'Oil', 'Salt', 'Carrot', 'Egg'],
    );

    mediumRecipe = createRecipe(
      id: 'r3',
      name: 'Medium Recipe',
      ingredients: ['Rice', 'Egg'],
    );

    lowRecipe = createRecipe(
      id: 'r4',
      name: 'Low Recipe',
      ingredients: ['Rice', 'Egg', 'Tomato'],
    );

    noMatchRecipe = createRecipe(
      id: 'r5',
      name: 'No Match Recipe',
      ingredients: ['Banana', 'Apple'],
    );

    personalRecipe = createRecipe(
      id: 'p1',
      name: 'Personal Recipe',
      source: 'personal',
      ingredients: ['Rice', 'Salt'],
    );
  });

  RecommendationsController createController() {
    final controller = RecommendationsController(
      availableIngredientNames: ['Rice', 'Oil', 'Salt', 'Carrot'],
      defaultRecipes: [
        fullRecipe,
        highRecipe,
        mediumRecipe,
        lowRecipe,
        noMatchRecipe,
      ],
      personalRecipes: [personalRecipe],
    );

    addTearDown(controller.dispose);

    return controller;
  }

  RecommendationsController createEmptyController() {
    final controller = RecommendationsController();

    addTearDown(controller.dispose);

    return controller;
  }

  group('Recommendations Controller Initialization Tests', () {
    test('RC01 - Initializes with empty ingredients', () {
      final controller = createEmptyController();

      expect(controller.availableIngredientNames, isEmpty);
      expect(controller.availableIngredientCount, 0);
      expect(controller.hasIngredients, isFalse);
    });

    test('RC02 - Initializes with empty recipes', () {
      final controller = createEmptyController();

      expect(controller.defaultRecipes, isEmpty);
      expect(controller.personalRecipes, isEmpty);
      expect(controller.totalRecipeCount, 0);
      expect(controller.hasRecipes, isFalse);
    });

    test('RC03 - Initializes with empty recommendations', () {
      final controller = createEmptyController();

      expect(controller.recommendations, isEmpty);
      expect(controller.recommendationCount, 0);
      expect(controller.hasRecommendations, isFalse);
    });

    test('RC04 - Initializes with All Matches filter', () {
      final controller = createEmptyController();

      expect(controller.selectedFilter, 'All Matches');
      expect(controller.hasActiveFilter, isFalse);
    });

    test('RC05 - Provides all supported filters', () {
      expect(RecommendationsController.filters, [
        'All Matches',
        'Full Match',
        'High Match',
        'Medium Match',
        'Low Match',
      ]);
    });

    test('RC06 - Initializes empty match counts', () {
      final controller = createEmptyController();

      expect(controller.fullMatchCount, 0);
      expect(controller.highMatchCount, 0);
      expect(controller.mediumMatchCount, 0);
      expect(controller.lowMatchCount, 0);
      expect(controller.resultCount, 0);
    });

    test('RC07 - Generates recommendations during initialization', () {
      final controller = createController();

      expect(controller.hasRecommendations, isTrue);
      expect(controller.recommendationCount, 5);
    });
  });

  group('Ingredient Data Management Tests', () {
    test('RC08 - Normalizes ingredient names', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['RICE', 'Salt'],
      );

      addTearDown(controller.dispose);

      expect(controller.availableIngredientNames, {'rice', 'salt'});
    });

    test('RC09 - Removes duplicate ingredients', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Rice', 'RICE'],
      );

      addTearDown(controller.dispose);

      expect(controller.availableIngredientCount, 1);
    });

    test('RC10 - Trims surrounding whitespace', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['  Rice  ', ' Salt '],
      );

      addTearDown(controller.dispose);

      expect(controller.availableIngredientNames, {'rice', 'salt'});
    });

    test('RC11 - Normalizes internal whitespace', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Green   Peas', 'green peas'],
      );

      addTearDown(controller.dispose);

      expect(controller.availableIngredientNames, {'green peas'});
    });

    test('RC12 - Removes empty ingredient names', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['', ' ', '\t', 'Rice'],
      );

      addTearDown(controller.dispose);

      expect(controller.availableIngredientNames, {'rice'});
    });

    test('RC13 - Handles only blank ingredient names', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['', '   ', '\t'],
      );

      addTearDown(controller.dispose);

      expect(controller.hasIngredients, isFalse);
      expect(controller.availableIngredientCount, 0);
    });

    test('RC14 - Calculates available ingredient count', () {
      final controller = createController();

      expect(controller.availableIngredientCount, 4);
      expect(controller.hasIngredients, isTrue);
    });
  });

  group('Recipe Data Management Tests', () {
    test('RC15 - Stores default recipes', () {
      final controller = createController();

      expect(controller.defaultRecipes.length, 5);
      expect(
        controller.defaultRecipes.every((recipe) => recipe.isDefault),
        isTrue,
      );
    });

    test('RC16 - Stores personal recipes', () {
      final controller = createController();

      expect(controller.personalRecipes.length, 1);
      expect(controller.personalRecipes.first.isPersonal, isTrue);
    });

    test('RC17 - Calculates combined recipe count', () {
      final controller = createController();

      expect(controller.totalRecipeCount, 6);
      expect(controller.hasRecipes, isTrue);
    });

    test('RC18 - Rejects personal recipes from default collection', () {
      final controller = RecommendationsController(
        defaultRecipes: [fullRecipe, personalRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.defaultRecipes, [fullRecipe]);
    });

    test('RC19 - Rejects default recipes from personal collection', () {
      final controller = RecommendationsController(
        personalRecipes: [personalRecipe, fullRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.personalRecipes, [personalRecipe]);
    });

    test('RC20 - Rejects unsupported recipe sources', () {
      final invalidRecipe = createRecipe(
        id: 'invalid',
        name: 'Invalid Recipe',
        source: 'unknown',
        ingredients: ['Rice'],
      );

      final controller = RecommendationsController(
        defaultRecipes: [invalidRecipe],
        personalRecipes: [invalidRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.totalRecipeCount, 0);
      expect(controller.hasRecipes, isFalse);
    });

    test('RC21 - Supports default recipes without personal recipes', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Oil'],
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.recommendationCount, 1);
      expect(controller.recommendations.first.recipe.isDefault, isTrue);
    });

    test('RC22 - Supports personal recipes without default recipes', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Salt'],
        personalRecipes: [personalRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.recommendationCount, 1);
      expect(controller.recommendations.first.recipe.isPersonal, isTrue);
    });
  });

  group('Recommendation Generation Tests', () {
    test('RC23 - Combines default and personal recommendations', () {
      final controller = createController();

      expect(
        controller.recommendations.any((result) => result.recipe.isDefault),
        isTrue,
      );

      expect(
        controller.recommendations.any((result) => result.recipe.isPersonal),
        isTrue,
      );
    });

    test('RC24 - Excludes recipes without matching ingredients', () {
      final controller = createController();

      expect(
        controller.recommendations.any((result) => result.recipe.id == 'r5'),
        isFalse,
      );
    });

    test('RC25 - Sorts recommendations by match ratio', () {
      final controller = createController();

      expect(
        controller.recommendations
            .map((result) => result.matchPercentage)
            .toList(),
        [100, 100, 80, 50, 33],
      );
    });

    test('RC26 - Sorts equal matches alphabetically', () {
      final controller = createController();

      expect(
        controller.recommendations.map((result) => result.recipe.id).toList(),
        ['r1', 'p1', 'r2', 'r3', 'r4'],
      );
    });

    test('RC27 - Calculates full match count', () {
      final controller = createController();

      expect(controller.fullMatchCount, 2);
    });

    test('RC28 - Calculates high match count', () {
      final controller = createController();

      expect(controller.highMatchCount, 1);
    });

    test('RC29 - Calculates medium match count', () {
      final controller = createController();

      expect(controller.mediumMatchCount, 1);
    });

    test('RC30 - Calculates low match count', () {
      final controller = createController();

      expect(controller.lowMatchCount, 1);
    });

    test('RC31 - Match level counts equal recommendation count', () {
      final controller = createController();

      final total =
          controller.fullMatchCount +
          controller.highMatchCount +
          controller.mediumMatchCount +
          controller.lowMatchCount;

      expect(total, controller.recommendationCount);
    });
  });

  group('Recommendation Filter Tests', () {
    test('RC32 - All Matches displays every recommendation', () {
      final controller = createController();

      expect(controller.filteredRecommendations.length, 5);
      expect(controller.resultCount, 5);
    });

    test('RC33 - Filters full matches', () {
      final controller = createController();

      controller.updateFilter('Full Match');

      expect(controller.resultCount, 2);

      expect(
        controller.filteredRecommendations.every(
          (result) => result.isFullMatch,
        ),
        isTrue,
      );
    });

    test('RC34 - Filters high matches', () {
      final controller = createController();

      controller.updateFilter('High Match');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecommendations.first.recipe.id, 'r2');
    });

    test('RC35 - Filters medium matches', () {
      final controller = createController();

      controller.updateFilter('Medium Match');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecommendations.first.recipe.id, 'r3');
    });

    test('RC36 - Filters low matches', () {
      final controller = createController();

      controller.updateFilter('Low Match');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecommendations.first.recipe.id, 'r4');
    });

    test('RC37 - Identifies active filter', () {
      final controller = createController();

      controller.updateFilter('High Match');

      expect(controller.hasActiveFilter, isTrue);
      expect(controller.selectedFilter, 'High Match');
    });

    test('RC38 - Clears active filter', () {
      final controller = createController();

      controller.updateFilter('High Match');
      controller.clearFilter();

      expect(controller.selectedFilter, 'All Matches');
      expect(controller.hasActiveFilter, isFalse);
      expect(controller.resultCount, 5);
    });

    test('RC39 - Rejects unsupported filter values', () {
      final controller = createController();

      controller.updateFilter('Invalid Filter');

      expect(controller.selectedFilter, 'All Matches');
      expect(controller.resultCount, 5);
    });

    test('RC40 - Rejects empty filter values', () {
      final controller = createController();

      controller.updateFilter('');

      expect(controller.selectedFilter, 'All Matches');
    });

    test('RC41 - Preserves existing filter when invalid filter is used', () {
      final controller = createController();

      controller.updateFilter('Full Match');
      controller.updateFilter('Unknown');

      expect(controller.selectedFilter, 'Full Match');
      expect(controller.resultCount, 2);
    });

    test('RC42 - Filters do not modify overall summary counts', () {
      final controller = createController();

      controller.updateFilter('Low Match');

      expect(controller.recommendationCount, 5);
      expect(controller.fullMatchCount, 2);
      expect(controller.highMatchCount, 1);
      expect(controller.mediumMatchCount, 1);
      expect(controller.lowMatchCount, 1);
    });

    test('RC43 - Handles filters with no matching results', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Oil'],
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      controller.updateFilter('Low Match');

      expect(controller.filteredRecommendations, isEmpty);
      expect(controller.resultCount, 0);
      expect(controller.hasRecommendations, isTrue);
    });

    test('RC44 - Supports switching between multiple filters', () {
      final controller = createController();

      controller.updateFilter('Full Match');
      expect(controller.resultCount, 2);

      controller.updateFilter('Medium Match');
      expect(controller.resultCount, 1);

      controller.updateFilter('All Matches');
      expect(controller.resultCount, 5);
    });
  });

  group('Recommendation Data Update Tests', () {
    test('RC45 - Recalculates matches when ingredients change', () {
      final controller = createController();

      controller.updateData(
        availableIngredientNames: ['Rice'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(controller.availableIngredientCount, 1);
      expect(controller.recommendationCount, 1);
      expect(controller.recommendations.first.matchPercentage, 50);
    });

    test('RC46 - Updates full matches when ingredients are added', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice'],
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.fullMatchCount, 0);

      controller.updateData(
        availableIngredientNames: ['Rice', 'Oil'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(controller.fullMatchCount, 1);
    });

    test('RC47 - Removes recommendations when ingredients are deleted', () {
      final controller = createController();

      controller.updateData(
        availableIngredientNames: [],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(controller.hasIngredients, isFalse);
      expect(controller.recommendations, isEmpty);
    });

    test('RC48 - Includes newly added personal recipes', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Salt'],
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      controller.updateData(
        availableIngredientNames: ['Rice', 'Salt'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [personalRecipe],
      );

      expect(controller.totalRecipeCount, 2);
      expect(controller.recommendationCount, 2);
      expect(controller.fullMatchCount, 1);
    });

    test('RC49 - Removes deleted personal recipes', () {
      final controller = createController();

      controller.updateData(
        availableIngredientNames: ['Rice', 'Oil'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(controller.personalRecipes, isEmpty);
      expect(controller.recommendationCount, 1);
    });

    test('RC50 - Updates recommendations after recipe editing', () {
      final controller = createController();

      final updatedRecipe = createRecipe(
        id: 'p1',
        name: 'Updated Personal Recipe',
        source: 'personal',
        ingredients: ['Rice', 'Salt', 'Egg'],
      );

      controller.updateData(
        availableIngredientNames: ['Rice', 'Salt'],
        defaultRecipes: [],
        personalRecipes: [updatedRecipe],
      );

      expect(controller.recommendations.first.matchPercentage, 66);

      expect(
        controller.recommendations.first.recipe.name,
        'Updated Personal Recipe',
      );
    });

    test('RC51 - Preserves selected filter during data updates', () {
      final controller = createController();

      controller.updateFilter('Full Match');

      controller.updateData(
        availableIngredientNames: ['Rice'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(controller.selectedFilter, 'Full Match');
      expect(controller.resultCount, 0);
      expect(controller.recommendationCount, 1);
    });

    test('RC52 - Normalizes ingredient names during data updates', () {
      final controller = createEmptyController();

      controller.updateData(
        availableIngredientNames: ['RICE', ' rice ', ' OIL ', ''],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(controller.availableIngredientNames, {'rice', 'oil'});
      expect(controller.fullMatchCount, 1);
    });

    test('RC53 - Refreshes recommendations using current data', () {
      final controller = createController();

      final originalIds = controller.recommendations
          .map((result) => result.recipe.id)
          .toList();

      controller.refreshRecommendations();

      expect(
        controller.recommendations.map((result) => result.recipe.id).toList(),
        originalIds,
      );
    });

    test('RC54 - Preserves filter during recommendation refresh', () {
      final controller = createController();

      controller.updateFilter('High Match');
      controller.refreshRecommendations();

      expect(controller.selectedFilter, 'High Match');
      expect(controller.resultCount, 1);
    });
  });

  group('Controller State Notification Tests', () {
    test('RC55 - Notifies listeners after filter changes', () {
      final controller = createController();
      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.updateFilter('Full Match');

      expect(notifications, 1);
    });

    test('RC56 - Does not notify for unchanged filter', () {
      final controller = createController();
      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.updateFilter('All Matches');

      expect(notifications, 0);
    });

    test('RC57 - Does not notify for invalid filter', () {
      final controller = createController();
      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.updateFilter('Invalid');

      expect(notifications, 0);
    });

    test('RC58 - Notifies listeners when clearing active filter', () {
      final controller = createController();

      controller.updateFilter('Full Match');

      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.clearFilter();

      expect(notifications, 1);
    });

    test('RC59 - Does not notify when no active filter exists', () {
      final controller = createController();
      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.clearFilter();

      expect(notifications, 0);
    });

    test('RC60 - Notifies listeners after data updates', () {
      final controller = createController();
      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.updateData(
        availableIngredientNames: ['Rice'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(notifications, 1);
    });

    test('RC61 - Notifies listeners after refreshing recommendations', () {
      final controller = createController();
      var notifications = 0;

      controller.addListener(() => notifications++);

      controller.refreshRecommendations();

      expect(notifications, 1);
    });

    test('RC62 - Updates results before notifying listeners', () {
      final controller = createController();
      var observedCount = -1;

      controller.addListener(() {
        observedCount = controller.recommendationCount;
      });

      controller.updateData(
        availableIngredientNames: [],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      expect(observedCount, 0);
    });
  });

  group('Controller Data Immutability Tests', () {
    test('RC63 - Protects available ingredient names', () {
      final controller = createController();

      expect(
        () => controller.availableIngredientNames.add('banana'),
        throwsUnsupportedError,
      );
    });

    test('RC64 - Protects default recipe collection', () {
      final controller = createController();

      expect(
        () => controller.defaultRecipes.add(fullRecipe),
        throwsUnsupportedError,
      );
    });

    test('RC65 - Protects personal recipe collection', () {
      final controller = createController();

      expect(() => controller.personalRecipes.clear(), throwsUnsupportedError);
    });

    test('RC66 - Protects recommendation collection', () {
      final controller = createController();

      expect(
        () => controller.recommendations.removeAt(0),
        throwsUnsupportedError,
      );
    });

    test('RC67 - Protects filtered recommendations', () {
      final controller = createController();

      controller.updateFilter('Full Match');

      expect(
        () => controller.filteredRecommendations.clear(),
        throwsUnsupportedError,
      );
    });

    test('RC68 - Protects supported filter options', () {
      expect(
        () => RecommendationsController.filters.add('Invalid'),
        throwsUnsupportedError,
      );
    });

    test('RC69 - Protects ingredients from external list changes', () {
      final ingredients = ['Rice', 'Oil'];

      final controller = RecommendationsController(
        availableIngredientNames: ingredients,
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      ingredients.clear();

      expect(controller.availableIngredientCount, 2);
      expect(controller.fullMatchCount, 1);
    });

    test('RC70 - Protects recipes from external list changes', () {
      final recipes = [fullRecipe];

      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Oil'],
        defaultRecipes: recipes,
      );

      addTearDown(controller.dispose);

      recipes.clear();

      expect(controller.totalRecipeCount, 1);
      expect(controller.recommendationCount, 1);
    });
  });

  group('Controller Empty State Tests', () {
    test('RC71 - Handles recipes without available ingredients', () {
      final controller = RecommendationsController(
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.hasRecipes, isTrue);
      expect(controller.hasIngredients, isFalse);
      expect(controller.hasRecommendations, isFalse);
    });

    test('RC72 - Handles ingredients without recipes', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice'],
      );

      addTearDown(controller.dispose);

      expect(controller.hasIngredients, isTrue);
      expect(controller.hasRecipes, isFalse);
      expect(controller.hasRecommendations, isFalse);
    });

    test('RC73 - Handles recipes without matching ingredients', () {
      final controller = RecommendationsController(
        availableIngredientNames: ['Banana'],
        defaultRecipes: [fullRecipe],
      );

      addTearDown(controller.dispose);

      expect(controller.hasIngredients, isTrue);
      expect(controller.hasRecipes, isTrue);
      expect(controller.hasRecommendations, isFalse);
      expect(controller.resultCount, 0);
    });

    test('RC74 - Handles empty data updates', () {
      final controller = createController();

      controller.updateData(
        availableIngredientNames: [],
        defaultRecipes: [],
        personalRecipes: [],
      );

      expect(controller.hasIngredients, isFalse);
      expect(controller.hasRecipes, isFalse);
      expect(controller.hasRecommendations, isFalse);
      expect(controller.recommendationCount, 0);
    });

    test('RC75 - Refreshes empty recommendations safely', () {
      final controller = createEmptyController();

      controller.refreshRecommendations();

      expect(controller.recommendations, isEmpty);
      expect(controller.resultCount, 0);
    });
  });
}
