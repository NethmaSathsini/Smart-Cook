import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/favourites_controller.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/controllers/recipe_collection_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/views/favourites/favourites_screen.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';

void main() {
  late FavouritesController favouritesController;
  late RecipeCollectionController collectionController;
  late MyRecipesController myRecipesController;
  late RecipeModel rice;
  late RecipeModel pasta;
  late RecipeModel personalRecipe;

  RecipeModel createPersonalRecipe({String name = 'Homemade Carrot Rice'}) {
    return RecipeModel(
      id: 'personal_001',
      name: name,
      description: 'A homemade recipe for testing.',
      category: 'Lunch',
      difficulty: 'Easy',
      prepTime: 10,
      cookTime: 15,
      servings: 2,
      imagePath: '',
      ingredients: [],
      instructions: ['Prepare the ingredients.'],
      source: 'personal',
      ownerId: 'test_user',
    );
  }

  setUp(() {
    favouritesController = FavouritesController();
    collectionController = RecipeCollectionController();

    rice = collectionController.recipes.firstWhere(
      (recipe) => recipe.id == 'recipe_001',
    );

    pasta = collectionController.recipes.firstWhere(
      (recipe) => recipe.id == 'recipe_002',
    );

    personalRecipe = createPersonalRecipe();

    myRecipesController = MyRecipesController(initialRecipes: [personalRecipe]);
  });

  tearDown(() {
    favouritesController.dispose();
    collectionController.dispose();
    myRecipesController.dispose();
  });

  Widget buildTestApp({VoidCallback? onBrowseRecipes, double textScale = 1.0}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: favouritesController),
        ChangeNotifierProvider.value(value: collectionController),
        ChangeNotifierProvider.value(value: myRecipesController),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: FavouritesScreen(onBrowseRecipes: onBrowseRecipes),
      ),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    VoidCallback? onBrowseRecipes,
    double textScale = 1.0,
    Size size = const Size(800, 1200),
  }) async {
    await tester.binding.setSurfaceSize(size);

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      buildTestApp(onBrowseRecipes: onBrowseRecipes, textScale: textScale),
    );

    await tester.pumpAndSettle();
  }

  void addAllFavourites() {
    favouritesController.addFavourite(rice);
    favouritesController.addFavourite(pasta);
    favouritesController.addFavourite(personalRecipe);
  }

  Finder recipeCard(RecipeModel recipe) {
    return find.byKey(ValueKey('${recipe.source}_${recipe.id}'));
  }

  Finder searchField() {
    return find.byType(TextField);
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(searchField(), query);
    await tester.pumpAndSettle();
  }

  group('Favourites Screen Rendering Tests', () {
    testWidgets('FS01 - Display screen title', (tester) async {
      await pumpScreen(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Favourites'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('FS02 - Display screen heading', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Your Favourite Recipes'), findsOneWidget);
    });

    testWidgets('FS03 - Display screen description', (tester) async {
      await pumpScreen(tester);

      expect(
        find.text('All your favourite meals in one place.'),
        findsOneWidget,
      );
    });

    testWidgets('FS04 - Display empty favourites state', (tester) async {
      await pumpScreen(tester);

      expect(find.text('No Favourites Yet'), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);
    });

    testWidgets('FS05 - Hide search field when empty', (tester) async {
      await pumpScreen(tester);

      expect(searchField(), findsNothing);
    });

    testWidgets('FS06 - Display Browse Recipes action', (tester) async {
      await pumpScreen(tester, onBrowseRecipes: () {});

      expect(find.text('Browse Recipes'), findsOneWidget);
    });

    testWidgets('FS07 - Hide unavailable browse action', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Browse Recipes'), findsNothing);
    });

    testWidgets('FS08 - Browse Recipes triggers callback', (tester) async {
      int calls = 0;

      await pumpScreen(tester, onBrowseRecipes: () => calls++);

      await tester.ensureVisible(find.text('Browse Recipes'));
      await tester.tap(find.text('Browse Recipes'));
      await tester.pumpAndSettle();

      expect(calls, 1);
    });
  });

  group('Saved Recipe Display Tests', () {
    testWidgets('FS09 - Display saved default recipe', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      expect(recipeCard(rice), findsOneWidget);
      expect(find.text(rice.name), findsOneWidget);
    });

    testWidgets('FS10 - Display saved personal recipe', (tester) async {
      favouritesController.addFavourite(personalRecipe);

      await pumpScreen(tester);

      expect(recipeCard(personalRecipe), findsOneWidget);
      expect(find.text(personalRecipe.name), findsOneWidget);
    });

    testWidgets('FS11 - Display multiple saved recipes', (tester) async {
      addAllFavourites();

      await pumpScreen(tester);

      expect(find.byType(RecipeCard), findsNWidgets(3));
    });

    testWidgets('FS12 - Display singular favourite count', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      expect(find.text('1 favourite recipe'), findsOneWidget);
    });

    testWidgets('FS13 - Display plural favourite count', (tester) async {
      addAllFavourites();

      await pumpScreen(tester);

      expect(find.text('3 favourite recipes'), findsOneWidget);
    });

    testWidgets('FS14 - Exclude unsaved recipes', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      expect(recipeCard(rice), findsOneWidget);
      expect(recipeCard(pasta), findsNothing);
      expect(recipeCard(personalRecipe), findsNothing);
    });

    testWidgets('FS15 - Display active favourite icon', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      final card = tester.widget<RecipeCard>(recipeCard(rice));

      expect(card.isFavourite, isTrue);

      expect(
        find.descendant(
          of: recipeCard(rice),
          matching: find.byIcon(Icons.favorite),
        ),
        findsOneWidget,
      );
    });

    testWidgets('FS16 - Hide empty state when recipes exist', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      expect(find.text('No Favourites Yet'), findsNothing);
      expect(searchField(), findsOneWidget);
    });
  });

  group('Favourite Search Tests', () {
    setUp(() {
      addAllFavourites();
    });

    testWidgets('FS17 - Display search field', (tester) async {
      await pumpScreen(tester);

      final field = tester.widget<TextField>(searchField());

      expect(field.decoration?.hintText, 'Search favourites...');
    });

    testWidgets('FS18 - Search by partial recipe name', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'pasta');

      expect(recipeCard(pasta), findsOneWidget);
      expect(recipeCard(rice), findsNothing);
      expect(recipeCard(personalRecipe), findsNothing);
    });

    testWidgets('FS19 - Search is case insensitive', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'PASTA');

      expect(recipeCard(pasta), findsOneWidget);
      expect(find.byType(RecipeCard), findsOneWidget);
    });

    testWidgets('FS20 - Search ignores surrounding whitespace', (tester) async {
      await pumpScreen(tester);
      await search(tester, '  pasta  ');

      expect(recipeCard(pasta), findsOneWidget);
    });

    testWidgets('FS21 - Search returns multiple matches', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'rice');

      expect(recipeCard(rice), findsOneWidget);
      expect(recipeCard(personalRecipe), findsOneWidget);
      expect(recipeCard(pasta), findsNothing);
      expect(find.text('2 favourite recipes'), findsOneWidget);
    });

    testWidgets('FS22 - Display no matching recipes state', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'pizza');

      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 favourite recipes'), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);
    });

    testWidgets('FS23 - Clear search using suffix button', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'pasta');

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      expect(favouritesController.searchQuery, isEmpty);
      expect(find.byType(RecipeCard), findsNWidgets(3));
    });

    testWidgets('FS24 - Clear search from empty result state', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'pizza');

      await tester.ensureVisible(find.text('Clear Search'));
      await tester.tap(find.text('Clear Search'));
      await tester.pumpAndSettle();

      expect(favouritesController.searchQuery, isEmpty);
      expect(find.byType(RecipeCard), findsNWidgets(3));
    });

    testWidgets('FS25 - Search updates controller state', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'rice');

      expect(favouritesController.searchQuery, 'rice');
      expect(favouritesController.hasActiveSearch, isTrue);
    });

    testWidgets('FS26 - Restore existing search query', (tester) async {
      favouritesController.updateSearchQuery('pasta');

      await pumpScreen(tester);

      final field = tester.widget<TextField>(searchField());

      expect(field.controller?.text, 'pasta');
      expect(recipeCard(pasta), findsOneWidget);
      expect(recipeCard(rice), findsNothing);
    });

    testWidgets('FS27 - Search does not remove favourites', (tester) async {
      await pumpScreen(tester);
      await search(tester, 'pasta');

      expect(favouritesController.favouriteCount, 3);
      expect(find.byType(RecipeCard), findsOneWidget);
    });
  });

  group('Remove Favourite Tests', () {
    testWidgets('FS28 - Remove selected favourite', (tester) async {
      favouritesController.addFavourite(rice);
      favouritesController.addFavourite(pasta);

      await pumpScreen(tester);

      final removeButton = find.descendant(
        of: recipeCard(rice),
        matching: find.byTooltip('Remove from favourites'),
      );

      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pumpAndSettle();

      expect(recipeCard(rice), findsNothing);
      expect(recipeCard(pasta), findsOneWidget);
      expect(favouritesController.favouriteCount, 1);
      expect(favouritesController.isRecipeFavourite(rice), isFalse);
    });

    testWidgets('FS29 - Display removal confirmation message', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      final removeButton = find.byTooltip('Remove from favourites');

      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pumpAndSettle();

      expect(
        find.text('${rice.name} removed from favourites.'),
        findsOneWidget,
      );
    });

    testWidgets('FS30 - Removing last favourite shows empty state', (
      tester,
    ) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      final removeButton = find.byTooltip('Remove from favourites');

      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pumpAndSettle();

      expect(find.text('No Favourites Yet'), findsOneWidget);
      expect(searchField(), findsNothing);
      expect(favouritesController.hasFavourites, isFalse);
    });

    testWidgets('FS31 - Remove personal recipe favourite only', (tester) async {
      favouritesController.addFavourite(personalRecipe);

      await pumpScreen(tester);

      final removeButton = find.byTooltip('Remove from favourites');

      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pumpAndSettle();

      expect(favouritesController.favouriteCount, 0);
      expect(myRecipesController.recipeCount, 1);
      expect(myRecipesController.getRecipeById(personalRecipe.id), isNotNull);
    });
  });

  group('Recipe Navigation Tests', () {
    testWidgets('FS32 - Open saved default recipe details', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      final nameFinder = find.descendant(
        of: recipeCard(rice),
        matching: find.text(rice.name),
      );

      await tester.ensureVisible(nameFinder);
      await tester.tap(nameFinder);
      await tester.pumpAndSettle();

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);

      final screen = tester.widget<RecipeDetailsScreen>(
        find.byType(RecipeDetailsScreen),
      );

      expect(screen.recipe.id, rice.id);
      expect(screen.recipe.source, 'default');
    });

    testWidgets('FS33 - Open saved personal recipe details', (tester) async {
      favouritesController.addFavourite(personalRecipe);

      await pumpScreen(tester);

      final nameFinder = find.descendant(
        of: recipeCard(personalRecipe),
        matching: find.text(personalRecipe.name),
      );

      await tester.ensureVisible(nameFinder);
      await tester.tap(nameFinder);
      await tester.pumpAndSettle();

      final screen = tester.widget<RecipeDetailsScreen>(
        find.byType(RecipeDetailsScreen),
      );

      expect(screen.recipe.id, personalRecipe.id);
      expect(screen.recipe.source, 'personal');
    });

    testWidgets('FS34 - Return from details to favourites', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      final nameFinder = find.descendant(
        of: recipeCard(rice),
        matching: find.text(rice.name),
      );

      await tester.ensureVisible(nameFinder);
      await tester.tap(nameFinder);
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(FavouritesScreen), findsOneWidget);
      expect(recipeCard(rice), findsOneWidget);
    });
  });

  group('Reactive State Tests', () {
    testWidgets('FS35 - Display favourite added externally', (tester) async {
      await pumpScreen(tester);

      expect(find.text('No Favourites Yet'), findsOneWidget);

      favouritesController.addFavourite(rice);
      await tester.pumpAndSettle();

      expect(recipeCard(rice), findsOneWidget);
      expect(find.text('No Favourites Yet'), findsNothing);
    });

    testWidgets('FS36 - Reflect external favourite removal', (tester) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      favouritesController.removeFavourite(
        recipeId: rice.id,
        recipeSource: rice.source,
      );

      await tester.pumpAndSettle();

      expect(recipeCard(rice), findsNothing);
      expect(find.text('No Favourites Yet'), findsOneWidget);
    });

    testWidgets('FS37 - Display updated personal recipe name', (tester) async {
      favouritesController.addFavourite(personalRecipe);

      await pumpScreen(tester);

      final updatedRecipe = createPersonalRecipe(name: 'Updated Carrot Rice');

      expect(myRecipesController.updateRecipe(updatedRecipe), isTrue);

      await tester.pumpAndSettle();

      expect(find.text('Updated Carrot Rice'), findsOneWidget);
      expect(find.text(personalRecipe.name), findsNothing);
    });

    testWidgets('FS38 - Hide unavailable personal recipe', (tester) async {
      favouritesController.addFavourite(personalRecipe);

      await pumpScreen(tester);

      myRecipesController.deleteRecipe(personalRecipe.id);
      await tester.pumpAndSettle();

      expect(recipeCard(personalRecipe), findsNothing);
      expect(find.text('No Favourites Yet'), findsOneWidget);
    });

    testWidgets('FS39 - Collection search does not hide favourites', (
      tester,
    ) async {
      favouritesController.addFavourite(rice);

      await pumpScreen(tester);

      collectionController.updateSearchQuery('pasta');
      await tester.pumpAndSettle();

      expect(recipeCard(rice), findsOneWidget);
    });

    testWidgets('FS40 - Personal recipe search does not hide favourites', (
      tester,
    ) async {
      favouritesController.addFavourite(personalRecipe);

      await pumpScreen(tester);

      myRecipesController.updateSearchQuery('missing recipe');
      await tester.pumpAndSettle();

      expect(recipeCard(personalRecipe), findsOneWidget);
    });
  });

  group('Responsive Layout Tests', () {
    final sizes = <String, Size>{
      'Small phone': const Size(320, 568),
      'Standard phone': const Size(390, 844),
      'Landscape phone': const Size(844, 390),
      'Tablet': const Size(800, 1024),
      'Large tablet': const Size(1200, 900),
    };

    for (final entry in sizes.entries) {
      testWidgets('FS responsive - ${entry.key}', (tester) async {
        addAllFavourites();

        await pumpScreen(tester, size: entry.value);

        expect(tester.takeException(), isNull);
        expect(find.byType(RecipeCard), findsNWidgets(3));

        for (final recipe in [rice, pasta, personalRecipe]) {
          final rect = tester.getRect(recipeCard(recipe));

          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(entry.value.width + 0.5));
        }
      });
    }

    testWidgets('FS46 - Support increased text size', (tester) async {
      addAllFavourites();

      await pumpScreen(tester, size: const Size(390, 844), textScale: 1.5);

      expect(tester.takeException(), isNull);
      expect(find.byType(RecipeCard), findsNWidgets(3));

      for (final recipe in [rice, pasta, personalRecipe]) {
        final rect = tester.getRect(recipeCard(recipe));

        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(390.5));
      }
    });

    testWidgets('FS47 - Empty state supports small screens', (tester) async {
      await pumpScreen(
        tester,
        size: const Size(320, 568),
        textScale: 1.5,
        onBrowseRecipes: () {},
      );

      expect(tester.takeException(), isNull);
      expect(find.text('No Favourites Yet'), findsOneWidget);
      expect(find.text('Browse Recipes'), findsOneWidget);
    });
  });
}
