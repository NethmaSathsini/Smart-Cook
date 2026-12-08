import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/favourites_controller.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/controllers/recipe_collection_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/views/favourites/favourites_screen.dart';
import 'package:smart_cook/views/recipes/recipe_collection_screen.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';
import 'package:smart_cook/views/recommendations/recommendations_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';
import 'package:smart_cook/widgets/recipe/personal_recipe_card.dart';
import 'package:smart_cook/widgets/recipe/recommendation_card.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 1200));

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.lightTheme, home: const MainNavigationScreen()),
  );

  await tester.pumpAndSettle();
}

Future<void> selectTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );

  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();

  expect(finder.hitTestable(), findsOneWidget);

  await tester.tap(finder);
  await tester.pumpAndSettle();
}

BuildContext sharedContext(WidgetTester tester) {
  return tester.element(find.byType(HomeScreen, skipOffstage: false));
}

FavouritesController getFavouritesController(WidgetTester tester) {
  return sharedContext(tester).read<FavouritesController>();
}

MyRecipesController getMyRecipesController(WidgetTester tester) {
  return sharedContext(tester).read<MyRecipesController>();
}

RecipeModel getRiceRecipe(WidgetTester tester) {
  return sharedContext(tester)
      .read<RecipeCollectionController>()
      .recipes
      .firstWhere((recipe) => recipe.id == 'recipe_001');
}

RecipeModel getPastaRecipe(WidgetTester tester) {
  return sharedContext(tester)
      .read<RecipeCollectionController>()
      .recipes
      .firstWhere((recipe) => recipe.id == 'recipe_002');
}

Finder recipeCard(String name) {
  return find.byWidgetPredicate(
    (widget) => widget is RecipeCard && widget.name == name,
  );
}

Finder favouriteButton(Finder parent, {required bool isFavourite}) {
  return find.descendant(
    of: parent,
    matching: find.byTooltip(
      isFavourite ? 'Remove from favourites' : 'Add to favourites',
    ),
  );
}

Future<void> toggleFavourite(
  WidgetTester tester,
  Finder parent, {
  required bool isFavourite,
}) async {
  await tapVisible(tester, favouriteButton(parent, isFavourite: isFavourite));
}

int? getHomeFavouriteCount(WidgetTester tester) {
  final card = tester.widget<KitchenSummaryCard>(
    find.byWidgetPredicate(
      (widget) => widget is KitchenSummaryCard && widget.title == 'Favourites',
    ),
  );

  return card.count;
}

RecipeModel createPersonalRecipe() {
  return RecipeModel(
    id: 'personal_001',
    name: 'Simple Fried Egg',
    description: 'An easy homemade recipe.',
    category: 'Breakfast',
    difficulty: 'Easy',
    prepTime: 5,
    cookTime: 5,
    servings: 1,
    imagePath: '',
    source: 'personal',
    ownerId: 'test_user',
    ingredients: const [
      RecipeIngredientModel(
        name: 'Egg',
        normalizedName: 'egg',
        quantity: 1,
        unit: 'piece',
      ),
      RecipeIngredientModel(
        name: 'Oil',
        normalizedName: 'oil',
        quantity: 1,
        unit: 'tbsp',
      ),
    ],
    instructions: const ['Heat the oil.', 'Fry the egg.'],
  );
}

Future<void> addPersonalRecipe(WidgetTester tester) async {
  expect(
    getMyRecipesController(tester).addRecipe(createPersonalRecipe()),
    isTrue,
  );

  await tester.pumpAndSettle();
}

Future<void> openRecommendations(WidgetTester tester) async {
  final ingredientsController = sharedContext(tester)
      .read<IngredientsController>();

  final names = ['Cooked Rice', 'Carrot', 'Oil', 'Salt'];

  for (var i = 0; i < names.length; i++) {
    ingredientsController.addIngredient(
      id: 'ingredient_$i',
      name: names[i],
      quantity: 100,
      unit: 'g',
    );
  }

  await tester.pumpAndSettle();

  final home = tester.widget<HomeScreen>(find.byType(HomeScreen));

  home.onFindRecipes!();

  await tester.pumpAndSettle();

  expect(find.byType(RecommendationsScreen), findsOneWidget);
}

Future<Finder> findRecommendationCard(
  WidgetTester tester,
  String recipeId,
) async {
  final card = find.byWidgetPredicate(
    (widget) =>
        widget is RecommendationCard && widget.result.recipe.id == recipeId,
  );

  final scrollable = find.descendant(
    of: find.byType(RecommendationsScreen),
    matching: find.byType(Scrollable),
  );

  await tester.scrollUntilVisible(card, 200, scrollable: scrollable);

  await tester.pumpAndSettle();

  return card;
}

void main() {
  group('Favourites Navigation Integration Tests', () {
    testWidgets('FNI01 - Home favourite appears in Favourites', (tester) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);
      final controller = getFavouritesController(tester);

      await toggleFavourite(tester, recipeCard(rice.name), isFavourite: false);

      expect(controller.isRecipeFavourite(rice), isTrue);

      await selectTab(tester, 'Favourites');

      expect(find.byType(FavouritesScreen), findsOneWidget);
      expect(recipeCard(rice.name), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FNI02 - Home favourite updates collection heart', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);

      await toggleFavourite(tester, recipeCard(rice.name), isFavourite: false);

      await selectTab(tester, 'Recipes');

      final card = tester.widget<RecipeCard>(recipeCard(rice.name));

      expect(card.isFavourite, isTrue);
    });

    testWidgets('FNI03 - Collection favourite appears in Favourites', (
      tester,
    ) async {
      await pumpApp(tester);

      final pasta = getPastaRecipe(tester);

      await selectTab(tester, 'Recipes');

      await toggleFavourite(tester, recipeCard(pasta.name), isFavourite: false);

      await selectTab(tester, 'Favourites');

      expect(recipeCard(pasta.name), findsOneWidget);
      expect(getFavouritesController(tester).favouriteCount, 1);
    });

    testWidgets('FNI04 - Home summary count updates automatically', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);

      expect(getHomeFavouriteCount(tester), 0);

      await toggleFavourite(tester, recipeCard(rice.name), isFavourite: false);

      expect(getHomeFavouriteCount(tester), 1);

      await toggleFavourite(tester, recipeCard(rice.name), isFavourite: true);

      expect(getHomeFavouriteCount(tester), 0);
    });

    testWidgets('FNI05 - Recipe details uses shared favourite controller', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);
      final controller = getFavouritesController(tester);

      await selectTab(tester, 'Recipes');

      await tapVisible(
        tester,
        find.descendant(
          of: recipeCard(rice.name),
          matching: find.text(rice.name),
        ),
      );

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);

      final detailsContext = tester.element(find.byType(RecipeDetailsScreen));

      expect(
        identical(detailsContext.read<FavouritesController>(), controller),
        isTrue,
      );

      await toggleFavourite(
        tester,
        find.byType(RecipeDetailsScreen),
        isFavourite: false,
      );

      expect(controller.isRecipeFavourite(rice), isTrue);

      await tester.pageBack();
      await tester.pumpAndSettle();

      final card = tester.widget<RecipeCard>(recipeCard(rice.name));

      expect(card.isFavourite, isTrue);
    });

    testWidgets('FNI06 - Removing favourite updates collection and Home', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);

      getFavouritesController(tester).addFavourite(rice);

      await tester.pumpAndSettle();
      await selectTab(tester, 'Favourites');

      await toggleFavourite(tester, recipeCard(rice.name), isFavourite: true);

      expect(find.text('No Favourites Yet'), findsOneWidget);

      await selectTab(tester, 'Recipes');

      expect(
        tester.widget<RecipeCard>(recipeCard(rice.name)).isFavourite,
        isFalse,
      );

      await selectTab(tester, 'Home');

      expect(getHomeFavouriteCount(tester), 0);
    });

    testWidgets('FNI07 - Favourite removal from details updates saved list', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);

      getFavouritesController(tester).addFavourite(rice);

      await tester.pumpAndSettle();
      await selectTab(tester, 'Favourites');

      await tapVisible(
        tester,
        find.descendant(
          of: recipeCard(rice.name),
          matching: find.text(rice.name),
        ),
      );

      await toggleFavourite(
        tester,
        find.byType(RecipeDetailsScreen),
        isFavourite: true,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('No Favourites Yet'), findsOneWidget);
      expect(getFavouritesController(tester).favouriteCount, 0);
    });

    testWidgets('FNI08 - Personal recipe can be saved as favourite', (
      tester,
    ) async {
      await pumpApp(tester);
      await addPersonalRecipe(tester);
      await selectTab(tester, 'My Recipes');

      await toggleFavourite(
        tester,
        find.byType(PersonalRecipeCard),
        isFavourite: false,
      );

      await selectTab(tester, 'Favourites');

      expect(recipeCard('Simple Fried Egg'), findsOneWidget);
      expect(
        getFavouritesController(tester)
            .isFavourite(recipeId: 'personal_001', recipeSource: 'personal'),
        isTrue,
      );
    });

    testWidgets('FNI09 - Removing personal favourite preserves recipe', (
      tester,
    ) async {
      await pumpApp(tester);
      await addPersonalRecipe(tester);

      getFavouritesController(tester).addFavourite(createPersonalRecipe());

      await tester.pumpAndSettle();
      await selectTab(tester, 'Favourites');

      await toggleFavourite(
        tester,
        recipeCard('Simple Fried Egg'),
        isFavourite: true,
      );

      await selectTab(tester, 'My Recipes');

      expect(find.byType(PersonalRecipeCard), findsOneWidget);
      expect(getMyRecipesController(tester).recipeCount, 1);
      expect(getFavouritesController(tester).favouriteCount, 0);
    });

    testWidgets('FNI10 - Deleting personal recipe removes related favourite', (
      tester,
    ) async {
      await pumpApp(tester);
      await addPersonalRecipe(tester);

      final controller = getFavouritesController(tester);

      controller.addFavourite(createPersonalRecipe());
      controller.addFavourite(getRiceRecipe(tester));

      await tester.pumpAndSettle();
      await selectTab(tester, 'My Recipes');

      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(PersonalRecipeCard),
          matching: find.text('Delete'),
        ),
      );

      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );

      expect(getMyRecipesController(tester).recipeCount, 0);

      expect(
        controller.isFavourite(
          recipeId: 'personal_001',
          recipeSource: 'personal',
        ),
        isFalse,
      );

      expect(controller.favouriteCount, 1);

      await selectTab(tester, 'Favourites');

      expect(recipeCard('Simple Fried Egg'), findsNothing);
      expect(recipeCard('Vegetable Fried Rice'), findsOneWidget);
    });

    testWidgets('FNI11 - Cancelling deletion preserves favourite', (
      tester,
    ) async {
      await pumpApp(tester);
      await addPersonalRecipe(tester);

      final controller = getFavouritesController(tester);

      controller.addFavourite(createPersonalRecipe());

      await tester.pumpAndSettle();
      await selectTab(tester, 'My Recipes');

      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(PersonalRecipeCard),
          matching: find.text('Delete'),
        ),
      );

      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Cancel'),
        ),
      );

      expect(controller.favouriteCount, 1);
      expect(getMyRecipesController(tester).recipeCount, 1);
    });

    testWidgets('FNI12 - Recommendations uses same favourite controller', (
      tester,
    ) async {
      await pumpApp(tester);

      final controller = getFavouritesController(tester);

      await openRecommendations(tester);

      final recommendationsContext = tester.element(
        find.byType(RecommendationsScreen),
      );

      expect(
        identical(
          recommendationsContext.read<FavouritesController>(),
          controller,
        ),
        isTrue,
      );
    });

    testWidgets('FNI13 - Recommended recipe appears in Favourites', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);
      final controller = getFavouritesController(tester);

      await openRecommendations(tester);

      final card = await findRecommendationCard(tester, rice.id);

      await toggleFavourite(tester, card, isFavourite: false);

      expect(controller.isRecipeFavourite(rice), isTrue);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await selectTab(tester, 'Favourites');

      expect(recipeCard(rice.name), findsOneWidget);
    });

    testWidgets('FNI14 - Favourite state appears in recommendations', (
      tester,
    ) async {
      await pumpApp(tester);

      final rice = getRiceRecipe(tester);

      getFavouritesController(tester).addFavourite(rice);

      await tester.pumpAndSettle();
      await openRecommendations(tester);

      final card = await findRecommendationCard(tester, rice.id);

      expect(favouriteButton(card, isFavourite: true), findsOneWidget);

      await toggleFavourite(tester, card, isFavourite: true);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(getHomeFavouriteCount(tester), 0);
    });

    testWidgets('FNI15 - Favourite state survives tab navigation', (
      tester,
    ) async {
      await pumpApp(tester);

      final controller = getFavouritesController(tester);

      controller.addFavourite(getRiceRecipe(tester));
      controller.addFavourite(getPastaRecipe(tester));

      await tester.pumpAndSettle();

      for (final label in [
        'Recipes',
        'Ingredients',
        'My Recipes',
        'Favourites',
        'Home',
      ]) {
        await selectTab(tester, label);

        expect(identical(getFavouritesController(tester), controller), isTrue);

        expect(controller.favouriteCount, 2);
      }

      expect(getHomeFavouriteCount(tester), 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FNI16 - Favourite search survives tab navigation', (
      tester,
    ) async {
      await pumpApp(tester);

      final controller = getFavouritesController(tester);

      controller.addFavourite(getRiceRecipe(tester));
      controller.addFavourite(getPastaRecipe(tester));

      await tester.pumpAndSettle();
      await selectTab(tester, 'Favourites');

      final searchField = find.descendant(
        of: find.byType(FavouritesScreen),
        matching: find.byType(TextField),
      );

      await tester.enterText(searchField, 'pasta');
      await tester.pumpAndSettle();

      await selectTab(tester, 'Home');
      await selectTab(tester, 'Favourites');

      expect(controller.searchQuery, 'pasta');

      expect(tester.widget<TextField>(searchField).controller?.text, 'pasta');

      expect(recipeCard('Vegetable Pasta'), findsOneWidget);
      expect(recipeCard('Vegetable Fried Rice'), findsNothing);
      expect(controller.favouriteCount, 2);
    });

    testWidgets('FNI17 - Empty favourites browse action opens collection', (
      tester,
    ) async {
      await pumpApp(tester);
      await selectTab(tester, 'Favourites');

      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(FavouritesScreen),
          matching: find.text('Browse Recipes'),
        ),
      );

      expect(find.byType(RecipeCollectionScreen), findsOneWidget);

      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
