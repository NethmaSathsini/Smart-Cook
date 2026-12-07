import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';

RecipeModel createRecipe({
  String id = 'personal_001',
  String name = 'Homemade Pancakes',
  String source = 'personal',
  String? ownerId = 'test_user',
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'A simple homemade recipe.',
    category: 'Breakfast',
    difficulty: 'Easy',
    prepTime: 10,
    cookTime: 15,
    servings: 2,
    imagePath: '',
    source: source,
    ownerId: ownerId,
    ingredients: const [
      RecipeIngredientModel(
        name: 'Flour',
        normalizedName: 'flour',
        quantity: 1,
        unit: 'cup',
      ),
    ],
    instructions: const ['Prepare the ingredients.', 'Cook and serve.'],
  );
}

void main() {
  late MyRecipesController controller;
  late RecipeModel firstRecipe;
  late RecipeModel secondRecipe;

  setUp(() {
    firstRecipe = createRecipe();

    secondRecipe = createRecipe(id: 'personal_002', name: 'Chicken Fried Rice');

    controller = MyRecipesController(
      initialRecipes: [firstRecipe, secondRecipe],
    );
  });

  tearDown(() {
    controller.dispose();
  });

  group('My Recipes Controller - Initialization', () {
    test('UT03.1 - Initial recipes are loaded', () {
      expect(controller.recipes.length, 2);
      expect(controller.recipes, [firstRecipe, secondRecipe]);
    });

    test('UT03.2 - Empty controller initialization', () {
      final emptyController = MyRecipesController();
      addTearDown(emptyController.dispose);

      expect(emptyController.recipes, isEmpty);
      expect(emptyController.recipeCount, 0);
      expect(emptyController.hasRecipes, isFalse);
    });

    test('UT03.3 - Initial search query is empty', () {
      expect(controller.searchQuery, isEmpty);
    });

    test('UT03.4 - Initial search is inactive', () {
      expect(controller.hasActiveSearch, isFalse);
    });

    test('UT03.5 - Initial recipe count is correct', () {
      expect(controller.recipeCount, 2);
    });

    test('UT03.6 - Has recipes returns true', () {
      expect(controller.hasRecipes, isTrue);
    });

    test('UT03.7 - Initial result count is correct', () {
      expect(controller.resultCount, 2);
    });

    test('UT03.8 - Default recipe initialization is rejected', () {
      expect(
        () => MyRecipesController(
          initialRecipes: [createRecipe(source: 'default')],
        ),
        throwsArgumentError,
      );
    });

    test('UT03.9 - Duplicate initial recipe IDs are rejected', () {
      expect(
        () => MyRecipesController(initialRecipes: [firstRecipe, firstRecipe]),
        throwsArgumentError,
      );
    });

    test('UT03.10 - Empty initial recipe ID is rejected', () {
      expect(
        () => MyRecipesController(initialRecipes: [createRecipe(id: '')]),
        throwsArgumentError,
      );
    });

    test('UT03.11 - Recipe list cannot be modified directly', () {
      expect(() => controller.recipes.clear(), throwsUnsupportedError);

      expect(controller.recipeCount, 2);
    });
  });

  group('My Recipes Controller - Search', () {
    test('UT03.12 - Search by recipe name', () {
      controller.updateSearchQuery('Homemade Pancakes');

      expect(controller.filteredRecipes, [firstRecipe]);
    });

    test('UT03.13 - Partial name search', () {
      controller.updateSearchQuery('rice');

      expect(controller.filteredRecipes, [secondRecipe]);
    });

    test('UT03.14 - Case-insensitive search', () {
      controller.updateSearchQuery('PANCAKES');

      expect(controller.filteredRecipes, [firstRecipe]);
    });

    test('UT03.15 - Search ignores surrounding spaces', () {
      controller.updateSearchQuery('  pancakes  ');

      expect(controller.filteredRecipes, [firstRecipe]);
    });

    test('UT03.16 - Unmatched search returns empty results', () {
      controller.updateSearchQuery('pizza');

      expect(controller.filteredRecipes, isEmpty);
      expect(controller.resultCount, 0);
    });

    test('UT03.17 - Empty search returns all recipes', () {
      controller.updateSearchQuery('rice');
      controller.updateSearchQuery('');

      expect(controller.filteredRecipes.length, 2);
    });

    test('UT03.18 - Whitespace search returns all recipes', () {
      controller.updateSearchQuery('   ');

      expect(controller.filteredRecipes.length, 2);
      expect(controller.hasActiveSearch, isFalse);
    });

    test('UT03.19 - Active search is detected', () {
      controller.updateSearchQuery('rice');

      expect(controller.hasActiveSearch, isTrue);
    });

    test('UT03.20 - Clear search restores all recipes', () {
      controller.updateSearchQuery('rice');
      controller.clearSearch();

      expect(controller.searchQuery, isEmpty);
      expect(controller.filteredRecipes.length, 2);
      expect(controller.hasActiveSearch, isFalse);
    });

    test('UT03.21 - Clear whitespace search', () {
      controller.updateSearchQuery('   ');
      controller.clearSearch();

      expect(controller.searchQuery, isEmpty);
    });

    test('UT03.22 - Search does not change total recipe count', () {
      controller.updateSearchQuery('rice');

      expect(controller.recipeCount, 2);
      expect(controller.resultCount, 1);
    });

    test('UT03.23 - Filtered recipes cannot be modified directly', () {
      controller.updateSearchQuery('rice');

      expect(() => controller.filteredRecipes.clear(), throwsUnsupportedError);
    });
  });

  group('My Recipes Controller - Recipe Retrieval', () {
    test('UT03.24 - Retrieve recipe by valid ID', () {
      expect(controller.getRecipeById('personal_001'), firstRecipe);
    });

    test('UT03.25 - Unknown recipe ID returns null', () {
      expect(controller.getRecipeById('unknown'), isNull);
    });

    test('UT03.26 - Empty recipe ID returns null', () {
      expect(controller.getRecipeById(''), isNull);
    });
  });

  group('My Recipes Controller - Add Recipe', () {
    test('UT03.27 - Add valid personal recipe', () {
      final recipe = createRecipe(id: 'personal_003', name: 'Vegetable Soup');

      expect(controller.addRecipe(recipe), isTrue);
      expect(controller.recipeCount, 3);
      expect(controller.recipes, contains(recipe));
    });

    test('UT03.28 - Duplicate recipe ID is rejected', () {
      expect(controller.addRecipe(firstRecipe), isFalse);
      expect(controller.recipeCount, 2);
    });

    test('UT03.29 - Default recipe cannot be added', () {
      final recipe = createRecipe(id: 'default_001', source: 'default');

      expect(controller.addRecipe(recipe), isFalse);
      expect(controller.recipeCount, 2);
    });

    test('UT03.30 - Empty recipe ID is rejected', () {
      expect(controller.addRecipe(createRecipe(id: '')), isFalse);
    });

    test('UT03.31 - Whitespace recipe ID is rejected', () {
      expect(controller.addRecipe(createRecipe(id: '   ')), isFalse);
    });

    test('UT03.32 - Added recipe appears in active search', () {
      controller.updateSearchQuery('soup');

      final recipe = createRecipe(id: 'personal_003', name: 'Vegetable Soup');

      controller.addRecipe(recipe);

      expect(controller.filteredRecipes, [recipe]);
    });
  });

  group('My Recipes Controller - Update Recipe', () {
    test('UT03.33 - Update existing personal recipe', () {
      final updatedRecipe = createRecipe(name: 'Banana Pancakes');

      expect(controller.updateRecipe(updatedRecipe), isTrue);

      expect(controller.getRecipeById('personal_001')?.name, 'Banana Pancakes');

      expect(controller.recipeCount, 2);
    });

    test('UT03.34 - Update unknown recipe is rejected', () {
      final recipe = createRecipe(id: 'unknown');

      expect(controller.updateRecipe(recipe), isFalse);
    });

    test('UT03.35 - Update with default source is rejected', () {
      final recipe = createRecipe(source: 'default');

      expect(controller.updateRecipe(recipe), isFalse);
    });

    test('UT03.36 - Changing recipe owner is rejected', () {
      final recipe = createRecipe(ownerId: 'another_user');

      expect(controller.updateRecipe(recipe), isFalse);

      expect(controller.getRecipeById('personal_001')?.ownerId, 'test_user');
    });

    test('UT03.37 - Update with empty ID is rejected', () {
      expect(controller.updateRecipe(createRecipe(id: '')), isFalse);
    });

    test('UT03.38 - Search results reflect updated recipe', () {
      controller.updateSearchQuery('banana');

      expect(controller.filteredRecipes, isEmpty);

      final recipe = createRecipe(name: 'Banana Pancakes');

      controller.updateRecipe(recipe);

      expect(controller.filteredRecipes, [recipe]);
    });
  });

  group('My Recipes Controller - Delete Recipe', () {
    test('UT03.39 - Delete existing recipe', () {
      expect(controller.deleteRecipe('personal_001'), isTrue);

      expect(controller.recipeCount, 1);
      expect(controller.getRecipeById('personal_001'), isNull);
    });

    test('UT03.40 - Delete unknown recipe is rejected', () {
      expect(controller.deleteRecipe('unknown'), isFalse);

      expect(controller.recipeCount, 2);
    });

    test('UT03.41 - Delete empty recipe ID is rejected', () {
      expect(controller.deleteRecipe(''), isFalse);
    });

    test('UT03.42 - Delete final recipe creates empty collection', () {
      controller.deleteRecipe('personal_001');
      controller.deleteRecipe('personal_002');

      expect(controller.recipes, isEmpty);
      expect(controller.recipeCount, 0);
      expect(controller.hasRecipes, isFalse);
    });

    test('UT03.43 - Deleted recipe is removed from search results', () {
      controller.updateSearchQuery('pancakes');

      controller.deleteRecipe('personal_001');

      expect(controller.filteredRecipes, isEmpty);
      expect(controller.resultCount, 0);
    });

    test('UT03.44 - Repeated deletion is rejected', () {
      expect(controller.deleteRecipe('personal_001'), isTrue);

      expect(controller.deleteRecipe('personal_001'), isFalse);
    });
  });

  group('My Recipes Controller - State Notifications', () {
    test('UT03.45 - Search change notifies listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateSearchQuery('rice');

      expect(notifications, 1);
    });

    test('UT03.46 - Unchanged search does not notify listeners', () {
      controller.updateSearchQuery('rice');

      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateSearchQuery('rice');

      expect(notifications, 0);
    });

    test('UT03.47 - Clear search notifies listeners', () {
      controller.updateSearchQuery('rice');

      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.clearSearch();

      expect(notifications, 1);
    });

    test('UT03.48 - Clearing empty search does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.clearSearch();

      expect(notifications, 0);
    });

    test('UT03.49 - Successful addition notifies listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.addRecipe(createRecipe(id: 'personal_003'));

      expect(notifications, 1);
    });

    test('UT03.50 - Rejected addition does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.addRecipe(firstRecipe);

      expect(notifications, 0);
    });

    test('UT03.51 - Successful update notifies listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateRecipe(createRecipe(name: 'Updated Pancakes'));

      expect(notifications, 1);
    });

    test('UT03.52 - Rejected update does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateRecipe(createRecipe(id: 'unknown'));

      expect(notifications, 0);
    });

    test('UT03.53 - Successful deletion notifies listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.deleteRecipe('personal_001');

      expect(notifications, 1);
    });

    test('UT03.54 - Rejected deletion does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.deleteRecipe('unknown');

      expect(notifications, 0);
    });
  });
}
