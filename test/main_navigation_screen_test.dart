import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';
import 'package:smart_cook/views/recipes/recipe_collection_screen.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/views/recipes/my_recipes_screen.dart';
import 'package:smart_cook/widgets/recipe/personal_recipe_card.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/views/ingredients/my_ingredients_screen.dart';
import 'package:smart_cook/widgets/ingredient/ingredient_card.dart';
import 'package:smart_cook/views/favourites/favourites_screen.dart';

Widget buildTestApp() {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: const MainNavigationScreen(),
  );
}

Finder navigationTab(String label) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
}

int selectedIndex(WidgetTester tester) {
  return tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
}

Future<void> selectTab(WidgetTester tester, String label) async {
  await tester.tap(navigationTab(label));
  await tester.pumpAndSettle();
}

Future<void> tapHomeAction(WidgetTester tester, String label) async {
  final finder = find.descendant(
    of: find.byType(HomeScreen),
    matching: find.text(label),
  );

  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void expectSelectedScreen(WidgetTester tester, int index, String title) {
  expect(selectedIndex(tester), index);

  final navigationStack = find.byWidgetPredicate(
    (widget) =>
        widget is IndexedStack &&
        widget.children.length == 5 &&
        widget.children.first is HomeScreen,
  );

  expect(navigationStack, findsOneWidget);

  final stack = tester.widget<IndexedStack>(navigationStack);

  expect(stack.index, index);

  if (index == 0) {
    expect(find.byType(HomeScreen), findsOneWidget);
  } else if (index == 1) {
    expect(find.byType(RecipeCollectionScreen), findsOneWidget);
    expect(find.text(title), findsOneWidget);
  } else if (index == 2) {
    expect(find.byType(MyIngredientsScreen), findsOneWidget);

    expect(
      find.descendant(
        of: find.byType(MyIngredientsScreen),
        matching: find.text(title),
      ),
      findsOneWidget,
    );
  } else if (index == 4) {
    expect(find.byType(MyRecipesScreen), findsOneWidget);

    expect(
      find.descendant(
        of: find.byType(MyRecipesScreen),
        matching: find.text(title),
      ),
      findsOneWidget,
    );
  } else {
    final screen = stack.children[index];

    expect(index, 3);
    expect(screen, isA<FavouritesScreen>());
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text(title)),
      findsOneWidget,
    );
  }

  expect(tester.takeException(), isNull);
}

RecipeModel createPersonalRecipe({
  String id = 'personal_001',
  String name = 'Homemade Pancakes',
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
    source: 'personal',
    ownerId: 'test_user',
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

MyRecipesController getMyRecipesController(WidgetTester tester) {
  final context = tester.element(
    find.byType(MyRecipesScreen, skipOffstage: false),
  );

  return context.read<MyRecipesController>();
}

IngredientsController getIngredientsController(WidgetTester tester) {
  final context = tester.element(
    find.byType(MyIngredientsScreen, skipOffstage: false),
  );

  return context.read<IngredientsController>();
}

void addNavigationTestIngredients(IngredientsController controller) {
  controller.addIngredient(
    id: 'ingredient_001',
    name: 'Carrot',
    quantity: 200,
    unit: 'g',
  );

  controller.addIngredient(
    id: 'ingredient_002',
    name: 'Milk',
    quantity: 500,
    unit: 'ml',
  );
}

void expectDashboardCount(
  WidgetTester tester,
  String title,
  int expectedCount,
) {
  final finder = find.descendant(
    of: find.byType(HomeScreen),
    matching: find.byWidgetPredicate(
      (widget) => widget is KitchenSummaryCard && widget.title == title,
    ),
  );

  expect(finder, findsOneWidget);

  final card = tester.widget<KitchenSummaryCard>(finder);

  expect(card.count, expectedCount);

  expect(
    find.descendant(of: finder, matching: find.text('$expectedCount')),
    findsOneWidget,
  );
}

void main() {
  group('Main Navigation Widget Tests', () {
    testWidgets('WT13.1 - Initial Home Screen display', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(selectedIndex(tester), 0);
      expect(find.text('Hello, Chef!'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.2 - Navigation destinations display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(NavigationDestination), findsNWidgets(5));

      for (final label in [
        'Home',
        'Recipes',
        'Ingredients',
        'Favourites',
        'My Recipes',
      ]) {
        expect(navigationTab(label), findsOneWidget);
      }
    });

    testWidgets('WT13.3 - Recipes tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      expectSelectedScreen(tester, 1, 'Recipe Collection');
    });

    testWidgets('WT13.4 - Ingredients tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Ingredients');

      expectSelectedScreen(tester, 2, 'My Ingredients');
    });

    testWidgets('WT13.5 - Favourites tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Favourites');

      expectSelectedScreen(tester, 3, 'Favourites');
    });

    testWidgets('WT13.6 - My Recipes tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'My Recipes');

      expectSelectedScreen(tester, 4, 'My Recipes');
    });

    testWidgets('WT13.7 - Return to Home', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'Home');

      expect(selectedIndex(tester), 0);
      expect(find.text('Hello, Chef!'), findsOneWidget);
    });

    testWidgets('WT13.8 - Ingredients Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'Ingredients');

      expectSelectedScreen(tester, 2, 'My Ingredients');
    });

    testWidgets('WT13.9 - My Recipes Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'My Recipes');

      expectSelectedScreen(tester, 4, 'My Recipes');
    });

    testWidgets('WT13.10 - Favourites Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'Favourites');

      expectSelectedScreen(tester, 3, 'Favourites');
    });

    testWidgets('WT13.11 - Browse Recipes Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'Browse Recipes');

      expectSelectedScreen(tester, 1, 'Recipe Collection');
    });

    testWidgets('WT13.12 - View All navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'View All');

      expectSelectedScreen(tester, 1, 'Recipe Collection');
    });

    testWidgets('WT13.13 - Repeated tab switching', (tester) async {
      await tester.pumpWidget(buildTestApp());

      for (var i = 0; i < 3; i++) {
        await selectTab(tester, 'Recipes');
        expect(selectedIndex(tester), 1);

        await selectTab(tester, 'Ingredients');
        expect(selectedIndex(tester), 2);

        await selectTab(tester, 'Favourites');
        expect(selectedIndex(tester), 3);

        await selectTab(tester, 'My Recipes');
        expect(selectedIndex(tester), 4);

        await selectTab(tester, 'Home');
        expect(selectedIndex(tester), 0);
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.14 - Scroll position preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final scrollable = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.ensureVisible(find.byType(KitchenSummaryCard).last);
      await tester.pumpAndSettle();

      final initialOffset = tester
          .state<ScrollableState>(scrollable)
          .position
          .pixels;

      expect(initialOffset, greaterThan(0));

      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'Home');

      final restoredOffset = tester
          .state<ScrollableState>(scrollable)
          .position
          .pixels;

      expect(restoredOffset, closeTo(initialOffset, 0.1));
    });

    testWidgets('WT13.15 - Selected tab tapped again', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Ingredients');
      await selectTab(tester, 'Ingredients');

      expectSelectedScreen(tester, 2, 'My Ingredients');
    });

    testWidgets('WT13.16 - Recipe search state preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      await tester.enterText(find.byType(TextField), 'Rice');
      await tester.pumpAndSettle();

      expect(find.text('1 recipe found'), findsOneWidget);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'Recipes');

      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.controller!.text, 'Rice');
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.17 - Recipe category state preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      final lunchChip = find.widgetWithText(ChoiceChip, 'Lunch');

      await tester.ensureVisible(lunchChip);
      await tester.tap(lunchChip);
      await tester.pumpAndSettle();

      await selectTab(tester, 'Ingredients');
      await selectTab(tester, 'Recipes');

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Lunch'),
      );

      expect(chip.selected, isTrue);
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.18 - Empty result state preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      await tester.enterText(find.byType(TextField), 'Pizza');
      await tester.pumpAndSettle();

      expect(find.text('No Recipes Found'), findsOneWidget);

      await selectTab(tester, 'Favourites');
      await selectTab(tester, 'Recipes');

      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.controller!.text, 'Pizza');
      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 recipes found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.19 - My Recipes initial empty state', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'My Recipes');

      expect(find.byType(MyRecipesScreen), findsOneWidget);
      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(find.text('Add New Recipe'), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.20 - Shared My Recipes Controller is available', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'My Recipes');

      final controller = getMyRecipesController(tester);

      final homeContext = tester.element(
        find.byType(HomeScreen, skipOffstage: false),
      );

      final homeController = homeContext.read<MyRecipesController>();

      expect(controller, same(homeController));
      expect(controller.recipeCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.21 - Personal recipe data survives tab switching', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'My Recipes');

      final controller = getMyRecipesController(tester);

      controller.addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();

      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'My Recipes');

      expect(getMyRecipesController(tester), same(controller));

      expect(controller.recipeCount, 1);
      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.22 - Personal recipe search state is preserved', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'My Recipes');

      final controller = getMyRecipesController(tester);

      controller.addRecipe(createPersonalRecipe());

      controller.addRecipe(
        createPersonalRecipe(id: 'personal_002', name: 'Chicken Fried Rice'),
      );

      await tester.pumpAndSettle();

      final searchField = find.descendant(
        of: find.byType(MyRecipesScreen),
        matching: find.byType(TextField),
      );

      await tester.enterText(searchField, 'Rice');
      await tester.pumpAndSettle();

      expect(find.text('Chicken Fried Rice'), findsOneWidget);
      expect(find.text('Homemade Pancakes'), findsNothing);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'My Recipes');

      final field = tester.widget<TextField>(searchField);

      expect(field.controller?.text, 'Rice');
      expect(controller.searchQuery, 'Rice');
      expect(controller.recipeCount, 2);
      expect(controller.resultCount, 1);
      expect(find.text('Chicken Fried Rice'), findsOneWidget);
      expect(find.text('Homemade Pancakes'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.23 - Deleted recipe remains removed after navigation', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'My Recipes');

      final controller = getMyRecipesController(tester);

      controller.addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();

      final deleteAction = find.descendant(
        of: find.byType(PersonalRecipeCard),
        matching: find.text('Delete'),
      );

      await tester.ensureVisible(deleteAction);
      await tester.pumpAndSettle();
      await tester.tap(deleteAction);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      final confirmButton = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      );

      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      expect(controller.recipeCount, 0);
      expect(find.text('No Recipes Yet'), findsOneWidget);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'My Recipes');

      expect(controller.recipeCount, 0);
      expect(find.byType(PersonalRecipeCard), findsNothing);
      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.24 - Recipe search states remain independent', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'My Recipes');

      final controller = getMyRecipesController(tester);

      controller.addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Pancakes');

      await tester.pumpAndSettle();

      await selectTab(tester, 'Recipes');

      await tester.enterText(find.byType(TextField), 'Rice');

      await tester.pumpAndSettle();

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);

      await selectTab(tester, 'My Recipes');

      final personalSearchField = tester.widget<TextField>(
        find.byType(TextField),
      );

      expect(personalSearchField.controller?.text, 'Pancakes');

      expect(controller.searchQuery, 'Pancakes');
      expect(find.text('Homemade Pancakes'), findsOneWidget);

      await selectTab(tester, 'Recipes');

      final collectionSearchField = tester.widget<TextField>(
        find.byType(TextField),
      );

      expect(collectionSearchField.controller?.text, 'Rice');
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.25 - My Ingredients initial empty state', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'Ingredients');

      expect(find.byType(MyIngredientsScreen), findsOneWidget);
      expect(find.text('No Ingredients Yet'), findsOneWidget);
      expect(find.text('Add Ingredient'), findsOneWidget);
      expect(find.byType(IngredientCard), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.26 - Shared Ingredients Controller is available', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'Ingredients');

      final controller = getIngredientsController(tester);

      final homeContext = tester.element(
        find.byType(HomeScreen, skipOffstage: false),
      );

      final homeController = homeContext.read<IngredientsController>();

      expect(controller, same(homeController));
      expect(controller.ingredientCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.27 - Ingredient data survives tab switching', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'Ingredients');

      final controller = getIngredientsController(tester);

      addNavigationTestIngredients(controller);

      await tester.pumpAndSettle();

      expect(find.byType(IngredientCard), findsNWidgets(2));
      expect(find.text('2 ingredients available'), findsOneWidget);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'My Recipes');
      await selectTab(tester, 'Ingredients');

      expect(getIngredientsController(tester), same(controller));
      expect(controller.ingredientCount, 2);
      expect(find.text('Carrot'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(IngredientCard),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.28 - Ingredient search state is preserved', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await selectTab(tester, 'Ingredients');

      final controller = getIngredientsController(tester);

      addNavigationTestIngredients(controller);

      await tester.pumpAndSettle();

      final searchField = find.descendant(
        of: find.byType(MyIngredientsScreen),
        matching: find.byType(TextField),
      );

      await tester.enterText(searchField, 'Milk');
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is IngredientCard && widget.ingredient.name == 'Milk',
        ),
        findsOneWidget,
      );
      expect(find.text('Carrot'), findsNothing);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'Ingredients');

      final field = tester.widget<TextField>(searchField);

      expect(field.controller!.text, 'Milk');
      expect(controller.searchQuery, 'Milk');
      expect(controller.ingredientCount, 2);
      expect(controller.resultCount, 1);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is IngredientCard && widget.ingredient.name == 'Milk',
        ),
        findsOneWidget,
      );
      expect(find.text('Carrot'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'WT13.29 - Deleted ingredient remains removed after navigation',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await selectTab(tester, 'Ingredients');

        final controller = getIngredientsController(tester);

        controller.addIngredient(
          id: 'ingredient_001',
          name: 'Carrot',
          quantity: 200,
          unit: 'g',
        );

        await tester.pumpAndSettle();

        final deleteAction = find.descendant(
          of: find.byType(IngredientCard),
          matching: find.byTooltip('Delete ingredient'),
        );

        await tester.ensureVisible(deleteAction);
        await tester.pumpAndSettle();
        await tester.tap(deleteAction);
        await tester.pumpAndSettle();

        expect(find.text('Delete Ingredient'), findsOneWidget);

        final confirmButton = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        );

        await tester.tap(confirmButton);
        await tester.pumpAndSettle();

        expect(controller.ingredientCount, 0);
        expect(find.text('No Ingredients Yet'), findsOneWidget);

        await selectTab(tester, 'Home');
        await selectTab(tester, 'Ingredients');

        expect(controller.ingredientCount, 0);
        expect(find.byType(IngredientCard), findsNothing);
        expect(find.text('No Ingredients Yet'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'WT13.30 - Ingredient and recipe search states remain independent',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await selectTab(tester, 'Ingredients');

        final controller = getIngredientsController(tester);

        addNavigationTestIngredients(controller);

        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Milk');
        await tester.pumpAndSettle();

        await selectTab(tester, 'Recipes');

        await tester.enterText(find.byType(TextField), 'Rice');
        await tester.pumpAndSettle();

        expect(find.text('Vegetable Fried Rice'), findsOneWidget);

        await selectTab(tester, 'Ingredients');

        final ingredientSearchField = tester.widget<TextField>(
          find.byType(TextField),
        );

        expect(ingredientSearchField.controller!.text, 'Milk');
        expect(controller.searchQuery, 'Milk');
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is IngredientCard && widget.ingredient.name == 'Milk',
          ),
          findsOneWidget,
        );
        expect(find.text('Carrot'), findsNothing);

        await selectTab(tester, 'Recipes');

        final recipeSearchField = tester.widget<TextField>(
          find.byType(TextField),
        );

        expect(recipeSearchField.controller!.text, 'Rice');
        expect(find.text('Vegetable Fried Rice'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
  group('Home Dashboard Count Tests', () {
    testWidgets('HDC01 - Initial dashboard counts', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'Ingredients', 0);
      expectDashboardCount(tester, 'My Recipes', 0);
      expectDashboardCount(tester, 'Favourites', 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC02 - Ingredient count increases', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final controller = getIngredientsController(tester);

      addNavigationTestIngredients(controller);

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'Ingredients', 2);
      expectDashboardCount(tester, 'My Recipes', 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC03 - Ingredient update preserves count', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final controller = getIngredientsController(tester);

      addNavigationTestIngredients(controller);

      await tester.pumpAndSettle();

      expect(
        controller.updateIngredient(
          id: 'ingredient_001',
          name: 'Carrot',
          quantity: 300,
          unit: 'g',
        ),
        isTrue,
      );

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'Ingredients', 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC04 - Ingredient count decreases', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final controller = getIngredientsController(tester);

      addNavigationTestIngredients(controller);

      await tester.pumpAndSettle();

      expect(controller.deleteIngredient('ingredient_001'), isTrue);

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'Ingredients', 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC05 - Personal recipe count increases', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final controller = getMyRecipesController(tester);

      expect(controller.addRecipe(createPersonalRecipe()), isTrue);

      expect(
        controller.addRecipe(
          createPersonalRecipe(id: 'personal_002', name: 'Vegetable Soup'),
        ),
        isTrue,
      );

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'My Recipes', 2);
      expectDashboardCount(tester, 'Ingredients', 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC06 - Recipe update preserves count', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final controller = getMyRecipesController(tester);

      expect(controller.addRecipe(createPersonalRecipe()), isTrue);

      await tester.pumpAndSettle();

      expect(
        controller.updateRecipe(createPersonalRecipe(name: 'Banana Pancakes')),
        isTrue,
      );

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'My Recipes', 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC07 - Personal recipe count decreases', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final controller = getMyRecipesController(tester);

      controller.addRecipe(createPersonalRecipe());

      controller.addRecipe(
        createPersonalRecipe(id: 'personal_002', name: 'Vegetable Soup'),
      );

      await tester.pumpAndSettle();

      expect(controller.deleteRecipe('personal_001'), isTrue);

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'My Recipes', 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC08 - Search does not change dashboard totals', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final ingredientsController = getIngredientsController(tester);
      final recipesController = getMyRecipesController(tester);

      addNavigationTestIngredients(ingredientsController);

      recipesController.addRecipe(createPersonalRecipe());

      recipesController.addRecipe(
        createPersonalRecipe(id: 'personal_002', name: 'Vegetable Soup'),
      );

      ingredientsController.updateSearchQuery('Milk');
      recipesController.updateSearchQuery('Soup');

      await tester.pumpAndSettle();

      expect(ingredientsController.resultCount, 1);
      expect(recipesController.resultCount, 1);

      expectDashboardCount(tester, 'Ingredients', 2);
      expectDashboardCount(tester, 'My Recipes', 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC09 - Dashboard counts survive tab switching', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      addNavigationTestIngredients(getIngredientsController(tester));

      getMyRecipesController(tester).addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();

      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'Ingredients');
      await selectTab(tester, 'Favourites');
      await selectTab(tester, 'My Recipes');
      await selectTab(tester, 'Home');

      expectDashboardCount(tester, 'Ingredients', 2);
      expectDashboardCount(tester, 'My Recipes', 1);
      expectDashboardCount(tester, 'Favourites', 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HDC10 - Dashboard counts return to zero', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final ingredientsController = getIngredientsController(tester);
      final recipesController = getMyRecipesController(tester);

      addNavigationTestIngredients(ingredientsController);

      recipesController.addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'Ingredients', 2);
      expectDashboardCount(tester, 'My Recipes', 1);

      ingredientsController.deleteIngredient('ingredient_001');
      ingredientsController.deleteIngredient('ingredient_002');
      recipesController.deleteRecipe('personal_001');

      await tester.pumpAndSettle();

      expectDashboardCount(tester, 'Ingredients', 0);
      expectDashboardCount(tester, 'My Recipes', 0);
      expectDashboardCount(tester, 'Favourites', 0);
      expect(tester.takeException(), isNull);
    });
  });
}
