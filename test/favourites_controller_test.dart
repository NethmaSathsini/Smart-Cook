import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/favourites_controller.dart';
import 'package:smart_cook/models/favourite_model.dart';
import 'package:smart_cook/models/recipe_model.dart';

RecipeModel createRecipe({
  required String id,
  required String name,
  String source = 'default',
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'A simple recipe for testing.',
    category: 'Lunch',
    difficulty: 'Easy',
    prepTime: 10,
    cookTime: 15,
    servings: 2,
    imagePath: '',
    ingredients: [],
    instructions: ['Prepare the recipe.'],
    source: source,
    ownerId: source == 'personal' ? 'test_user' : null,
  );
}

void main() {
  late FavouritesController controller;
  late RecipeModel rice;
  late RecipeModel pasta;
  late RecipeModel personalRecipe;

  setUp(() {
    controller = FavouritesController();

    rice = createRecipe(id: 'recipe_001', name: 'Vegetable Fried Rice');

    pasta = createRecipe(id: 'recipe_002', name: 'Vegetable Pasta');

    personalRecipe = createRecipe(
      id: 'personal_001',
      name: 'Homemade Carrot Rice',
      source: 'personal',
    );
  });

  tearDown(() {
    controller.dispose();
  });

  group('Initial State Tests', () {
    test('FC01 - Initial favourites collection is empty', () {
      expect(controller.favourites, isEmpty);
      expect(controller.favouriteCount, 0);
      expect(controller.hasFavourites, isFalse);
    });

    test('FC02 - Initial search state is empty', () {
      expect(controller.searchQuery, isEmpty);
      expect(controller.hasActiveSearch, isFalse);
    });

    test('FC03 - Initialize controller with existing favourites', () {
      final initializedController = FavouritesController(
        initialFavourites: [
          FavouriteModel(recipeId: rice.id, recipeSource: rice.source),
        ],
      );

      addTearDown(initializedController.dispose);

      expect(initializedController.favouriteCount, 1);
      expect(initializedController.isRecipeFavourite(rice), isTrue);
    });

    test('FC04 - Prevent duplicate initial favourites', () {
      final initializedController = FavouritesController(
        initialFavourites: [
          FavouriteModel(recipeId: rice.id, recipeSource: rice.source),
          FavouriteModel(recipeId: rice.id, recipeSource: rice.source),
        ],
      );

      addTearDown(initializedController.dispose);

      expect(initializedController.favouriteCount, 1);
    });
  });

  group('Add Favourite Tests', () {
    test('FC05 - Add default recipe favourite', () {
      expect(controller.addFavourite(rice), isTrue);
      expect(controller.favouriteCount, 1);
      expect(controller.hasFavourites, isTrue);
      expect(controller.isRecipeFavourite(rice), isTrue);
    });

    test('FC06 - Add personal recipe favourite', () {
      expect(controller.addFavourite(personalRecipe), isTrue);
      expect(controller.favourites.single.isPersonal, isTrue);
    });

    test('FC07 - Add multiple favourites', () {
      controller.addFavourite(rice);
      controller.addFavourite(pasta);
      controller.addFavourite(personalRecipe);

      expect(controller.favouriteCount, 3);
    });

    test('FC08 - Prevent duplicate favourites', () {
      expect(controller.addFavourite(rice), isTrue);
      expect(controller.addFavourite(rice), isFalse);
      expect(controller.favouriteCount, 1);
    });

    test('FC09 - Store correct favourite information', () {
      controller.addFavourite(rice);

      final favourite = controller.favourites.single;

      expect(favourite.recipeId, rice.id);
      expect(favourite.recipeSource, rice.source);
      expect(favourite.id, 'default_recipe_001');
      expect(favourite.createdAt, isNotNull);
    });

    test('FC10 - Reject empty recipe ID', () {
      final invalidRecipe = createRecipe(id: '', name: 'Invalid Recipe');

      expect(controller.addFavourite(invalidRecipe), isFalse);
      expect(controller.favourites, isEmpty);
    });

    test('FC11 - Reject whitespace-only recipe ID', () {
      final invalidRecipe = createRecipe(id: '   ', name: 'Invalid Recipe');

      expect(controller.addFavourite(invalidRecipe), isFalse);
      expect(controller.favouriteCount, 0);
    });

    test('FC12 - Reject unsupported recipe source', () {
      final invalidRecipe = createRecipe(
        id: 'recipe_003',
        name: 'Invalid Recipe',
        source: 'unknown',
      );

      expect(controller.addFavourite(invalidRecipe), isFalse);
      expect(controller.favouriteCount, 0);
    });

    test('FC13 - Separate recipes with same ID and different sources', () {
      final personal = createRecipe(
        id: rice.id,
        name: 'Personal Rice',
        source: 'personal',
      );

      expect(controller.addFavourite(rice), isTrue);
      expect(controller.addFavourite(personal), isTrue);
      expect(controller.favouriteCount, 2);
      expect(controller.isRecipeFavourite(rice), isTrue);
      expect(controller.isRecipeFavourite(personal), isTrue);
    });
  });

  group('Favourite Status Tests', () {
    test('FC14 - Check existing favourite by ID and source', () {
      controller.addFavourite(rice);

      expect(
        controller.isFavourite(recipeId: rice.id, recipeSource: rice.source),
        isTrue,
      );
    });

    test('FC15 - Check unavailable favourite', () {
      expect(controller.isRecipeFavourite(rice), isFalse);
    });

    test('FC16 - Check favourite using incorrect source', () {
      controller.addFavourite(rice);

      expect(
        controller.isFavourite(recipeId: rice.id, recipeSource: 'personal'),
        isFalse,
      );
    });
  });

  group('Remove Favourite Tests', () {
    test('FC17 - Remove existing favourite', () {
      controller.addFavourite(rice);

      final removed = controller.removeFavourite(
        recipeId: rice.id,
        recipeSource: rice.source,
      );

      expect(removed, isTrue);
      expect(controller.favouriteCount, 0);
      expect(controller.hasFavourites, isFalse);
      expect(controller.isRecipeFavourite(rice), isFalse);
    });

    test('FC18 - Reject removal of unavailable favourite', () {
      expect(
        controller.removeFavourite(
          recipeId: rice.id,
          recipeSource: rice.source,
        ),
        isFalse,
      );
    });

    test('FC19 - Remove only the selected favourite', () {
      controller.addFavourite(rice);
      controller.addFavourite(pasta);

      controller.removeFavourite(recipeId: rice.id, recipeSource: rice.source);

      expect(controller.favouriteCount, 1);
      expect(controller.isRecipeFavourite(rice), isFalse);
      expect(controller.isRecipeFavourite(pasta), isTrue);
    });

    test('FC20 - Incorrect source does not remove favourite', () {
      controller.addFavourite(rice);

      expect(
        controller.removeFavourite(recipeId: rice.id, recipeSource: 'personal'),
        isFalse,
      );

      expect(controller.isRecipeFavourite(rice), isTrue);
    });
  });

  group('Toggle Favourite Tests', () {
    test('FC21 - Toggle adds an unsaved recipe', () {
      expect(controller.toggleFavourite(rice), isTrue);
      expect(controller.isRecipeFavourite(rice), isTrue);
    });

    test('FC22 - Toggle removes a saved recipe', () {
      controller.addFavourite(rice);

      expect(controller.toggleFavourite(rice), isTrue);
      expect(controller.isRecipeFavourite(rice), isFalse);
    });

    test('FC23 - Repeated toggling does not create duplicates', () {
      controller.toggleFavourite(rice);
      controller.toggleFavourite(rice);
      controller.toggleFavourite(rice);

      expect(controller.favouriteCount, 1);
      expect(controller.isRecipeFavourite(rice), isTrue);
    });

    test('FC24 - Toggle rejects invalid recipe', () {
      final invalidRecipe = createRecipe(id: '', name: 'Invalid Recipe');

      expect(controller.toggleFavourite(invalidRecipe), isFalse);
      expect(controller.favourites, isEmpty);
    });
  });

  group('Recipe Resolution Tests', () {
    test('FC25 - Resolve saved default recipes', () {
      controller.addFavourite(rice);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [rice, pasta],
        personalRecipes: [],
      );

      expect(results, [rice]);
    });

    test('FC26 - Resolve saved personal recipes', () {
      controller.addFavourite(personalRecipe);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [rice, pasta],
        personalRecipes: [personalRecipe],
      );

      expect(results, [personalRecipe]);
    });

    test('FC27 - Resolve default and personal favourites together', () {
      controller.addFavourite(rice);
      controller.addFavourite(personalRecipe);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [rice, pasta],
        personalRecipes: [personalRecipe],
      );

      expect(results, [rice, personalRecipe]);
    });

    test('FC28 - Preserve favourite insertion order', () {
      controller.addFavourite(pasta);
      controller.addFavourite(rice);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [rice, pasta],
        personalRecipes: [],
      );

      expect(results, [pasta, rice]);
    });

    test('FC29 - Skip unavailable recipes without deleting favourites', () {
      controller.addFavourite(rice);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [],
        personalRecipes: [],
      );

      expect(results, isEmpty);
      expect(controller.favouriteCount, 1);
      expect(controller.isRecipeFavourite(rice), isTrue);
    });

    test('FC30 - Resolve updated personal recipe details', () {
      controller.addFavourite(personalRecipe);

      final updatedRecipe = createRecipe(
        id: personalRecipe.id,
        name: 'Updated Vegetable Rice',
        source: 'personal',
      );

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [],
        personalRecipes: [updatedRecipe],
      );

      expect(results.single.name, 'Updated Vegetable Rice');
      expect(controller.isRecipeFavourite(updatedRecipe), isTrue);
      expect(controller.favouriteCount, 1);
    });

    test('FC31 - Resolve same recipe ID from different sources', () {
      final personal = createRecipe(
        id: rice.id,
        name: 'Personal Rice',
        source: 'personal',
      );

      controller.addFavourite(rice);
      controller.addFavourite(personal);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [rice],
        personalRecipes: [personal],
      );

      expect(results, [rice, personal]);
    });
  });

  group('Favourite Search Tests', () {
    setUp(() {
      controller.addFavourite(rice);
      controller.addFavourite(pasta);
      controller.addFavourite(personalRecipe);
    });

    List<RecipeModel> searchResults() {
      return controller.getFilteredFavouriteRecipes(
        defaultRecipes: [rice, pasta],
        personalRecipes: [personalRecipe],
      );
    }

    test('FC32 - Empty search returns all favourites', () {
      expect(searchResults().length, 3);
    });

    test('FC33 - Search by partial recipe name', () {
      controller.updateSearchQuery('pasta');

      expect(searchResults(), [pasta]);
      expect(controller.hasActiveSearch, isTrue);
    });

    test('FC34 - Search is case insensitive', () {
      controller.updateSearchQuery('PASTA');

      expect(searchResults(), [pasta]);
    });

    test('FC35 - Search ignores surrounding whitespace', () {
      controller.updateSearchQuery('  pasta  ');

      expect(searchResults(), [pasta]);
    });

    test('FC36 - Search returns multiple matching recipes', () {
      controller.updateSearchQuery('rice');

      expect(searchResults(), [rice, personalRecipe]);
    });

    test('FC37 - Search returns no results for unavailable name', () {
      controller.updateSearchQuery('pizza');

      expect(searchResults(), isEmpty);
    });

    test('FC38 - Whitespace-only search returns all favourites', () {
      controller.updateSearchQuery('   ');

      expect(controller.hasActiveSearch, isFalse);
      expect(searchResults().length, 3);
    });

    test('FC39 - Clear search restores all favourites', () {
      controller.updateSearchQuery('pasta');
      controller.clearSearch();

      expect(controller.searchQuery, isEmpty);
      expect(controller.hasActiveSearch, isFalse);
      expect(searchResults().length, 3);
    });

    test('FC40 - Searching does not change favourite count', () {
      controller.updateSearchQuery('pasta');

      expect(searchResults().length, 1);
      expect(controller.favouriteCount, 3);
    });
  });

  group('Personal Recipe Cleanup Tests', () {
    test('FC41 - Remove deleted personal recipe favourite', () {
      controller.addFavourite(personalRecipe);

      expect(
        controller.removePersonalRecipeFavourite(personalRecipe.id),
        isTrue,
      );

      expect(controller.isRecipeFavourite(personalRecipe), isFalse);
      expect(controller.favouriteCount, 0);
    });

    test('FC42 - Cleanup preserves default recipe favourites', () {
      controller.addFavourite(rice);
      controller.addFavourite(personalRecipe);

      controller.removePersonalRecipeFavourite(personalRecipe.id);

      expect(controller.favouriteCount, 1);
      expect(controller.isRecipeFavourite(rice), isTrue);
    });

    test('FC43 - Cleanup preserves default recipe with same ID', () {
      final personal = createRecipe(
        id: rice.id,
        name: 'Personal Rice',
        source: 'personal',
      );

      controller.addFavourite(rice);
      controller.addFavourite(personal);

      controller.removePersonalRecipeFavourite(personal.id);

      expect(controller.isRecipeFavourite(rice), isTrue);
      expect(controller.isRecipeFavourite(personal), isFalse);
      expect(controller.favouriteCount, 1);
    });

    test('FC44 - Cleanup handles unavailable personal favourite', () {
      expect(
        controller.removePersonalRecipeFavourite('missing_recipe'),
        isFalse,
      );
    });
  });

  group('State Notification Tests', () {
    test('FC45 - Adding favourite notifies listeners', () {
      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.addFavourite(rice);

      expect(notifications, 1);
    });

    test('FC46 - Duplicate addition does not notify listeners', () {
      controller.addFavourite(rice);

      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.addFavourite(rice);

      expect(notifications, 0);
    });

    test('FC47 - Removing favourite notifies listeners', () {
      controller.addFavourite(rice);

      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.removeFavourite(recipeId: rice.id, recipeSource: rice.source);

      expect(notifications, 1);
    });

    test('FC48 - Unsuccessful removal does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.removeFavourite(recipeId: rice.id, recipeSource: rice.source);

      expect(notifications, 0);
    });

    test('FC49 - Search changes notify listeners', () {
      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.updateSearchQuery('rice');

      expect(notifications, 1);
    });

    test('FC50 - Identical search query does not notify listeners', () {
      controller.updateSearchQuery('rice');

      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.updateSearchQuery('rice');

      expect(notifications, 0);
    });

    test('FC51 - Clearing active search notifies listeners', () {
      controller.updateSearchQuery('rice');

      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.clearSearch();

      expect(notifications, 1);
    });

    test('FC52 - Clearing empty search does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.clearSearch();

      expect(notifications, 0);
    });
  });

  group('Clear State Tests', () {
    test('FC53 - Clear all favourites and search state', () {
      controller.addFavourite(rice);
      controller.addFavourite(personalRecipe);
      controller.updateSearchQuery('rice');

      controller.clearFavourites();

      expect(controller.favourites, isEmpty);
      expect(controller.favouriteCount, 0);
      expect(controller.hasFavourites, isFalse);
      expect(controller.searchQuery, isEmpty);
      expect(controller.hasActiveSearch, isFalse);
    });

    test('FC54 - Clearing existing state notifies listeners once', () {
      controller.addFavourite(rice);
      controller.updateSearchQuery('rice');

      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.clearFavourites();

      expect(notifications, 1);
    });

    test('FC55 - Clearing empty state does not notify listeners', () {
      int notifications = 0;

      controller.addListener(() => notifications++);

      controller.clearFavourites();

      expect(notifications, 0);
    });

    test('FC56 - Clear search when favourites collection is empty', () {
      controller.updateSearchQuery('rice');

      controller.clearFavourites();

      expect(controller.searchQuery, isEmpty);
      expect(controller.hasActiveSearch, isFalse);
    });
  });

  group('Data Protection Tests', () {
    test('FC57 - Favourite collection cannot be modified externally', () {
      controller.addFavourite(rice);

      expect(() => controller.favourites.clear(), throwsUnsupportedError);

      expect(controller.favouriteCount, 1);
    });

    test('FC58 - Resolved recipe collection is unmodifiable', () {
      controller.addFavourite(rice);

      final results = controller.getFavouriteRecipes(
        defaultRecipes: [rice],
        personalRecipes: [],
      );

      expect(() => results.clear(), throwsUnsupportedError);
    });

    test('FC59 - Filtered recipe collection is unmodifiable', () {
      controller.addFavourite(rice);
      controller.updateSearchQuery('rice');

      final results = controller.getFilteredFavouriteRecipes(
        defaultRecipes: [rice],
        personalRecipes: [],
      );

      expect(() => results.clear(), throwsUnsupportedError);
    });

    test('FC60 - Separate controllers maintain independent state', () {
      final anotherController = FavouritesController();

      addTearDown(anotherController.dispose);

      controller.addFavourite(rice);

      expect(controller.favouriteCount, 1);
      expect(anotherController.favouriteCount, 0);
    });
  });
}
