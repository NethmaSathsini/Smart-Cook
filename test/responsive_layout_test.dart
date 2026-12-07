import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';
import 'package:smart_cook/views/recipes/recipe_collection_screen.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';
import 'package:smart_cook/widgets/common/empty_state.dart';
import 'package:smart_cook/core/data/sample_recipes.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';
import 'package:smart_cook/widgets/recipe/serving_size_selector.dart';
import 'package:smart_cook/widgets/recipe/recipe_ingredients_list.dart';
import 'package:smart_cook/widgets/recipe/cooking_instructions_list.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/views/recipes/my_recipes_screen.dart';
import 'package:smart_cook/widgets/recipe/personal_recipe_card.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/views/ingredients/my_ingredients_screen.dart';
import 'package:smart_cook/widgets/ingredient/ingredient_card.dart';

Widget buildTestApp({double textScale = 1.0, bool includeNavigation = false}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      );
    },
    home: includeNavigation ? const MainNavigationScreen() : const HomeScreen(),
  );
}

Future<void> configureScreen(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
}

Future<void> verifyHomeLayout(
  WidgetTester tester,
  Size size, {
  double textScale = 1.0,
}) async {
  await configureScreen(tester, size);

  await tester.pumpWidget(buildTestApp(textScale: textScale));

  await tester.pumpAndSettle();

  expect(find.byType(HomeScreen), findsOneWidget);
  expect(find.text('Hello, Chef!'), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.ensureVisible(find.text('Featured Recipes'));

  await tester.pumpAndSettle();

  expect(find.text('Featured Recipes'), findsOneWidget);
  expect(find.byType(KitchenSummaryCard), findsNWidgets(4));
  expect(tester.takeException(), isNull);
}

Future<void> verifyRecipeCollectionLayout(
  WidgetTester tester,
  Size size, {
  double textScale = 1.0,
}) async {
  await configureScreen(tester, size);

  await tester.pumpWidget(
    buildTestApp(textScale: textScale, includeNavigation: true),
  );

  await tester.pumpAndSettle();

  final recipesTab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text('Recipes'),
  );

  await tester.tap(recipesTab);
  await tester.pumpAndSettle();

  expect(find.byType(RecipeCollectionScreen), findsOneWidget);
  expect(find.text('Recipe Collection'), findsOneWidget);
  expect(find.byType(TextField), findsOneWidget);
  expect(find.byType(ChoiceChip), findsNWidgets(3));
  expect(find.byType(RecipeCard), findsNWidgets(2));
  expect(find.text('2 recipes found'), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));

  await tester.pumpAndSettle();

  expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

  expect(find.byType(DropdownButtonFormField<int>), findsOneWidget);

  expect(tester.takeException(), isNull);

  await tester.ensureVisible(find.byType(RecipeCard).last);
  await tester.pumpAndSettle();

  final screenWidth = size.width;

  for (final card in find.byType(RecipeCard).evaluate()) {
    final renderBox = card.renderObject as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    expect(position.dx, greaterThanOrEqualTo(-0.1));

    expect(
      position.dx + renderBox.size.width,
      lessThanOrEqualTo(screenWidth + 0.1),
    );
  }

  expect(tester.takeException(), isNull);
}

Future<void> pumpRecipeDetailsLayout(
  WidgetTester tester,
  Size size, {
  double textScale = 1.0,
}) async {
  await configureScreen(tester, size);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: RecipeDetailsScreen(recipe: SampleRecipes.featuredRecipes.first),
    ),
  );

  await tester.pumpAndSettle();
}

void verifyHorizontalBounds(
  WidgetTester tester,
  Finder finder,
  double screenWidth,
) {
  expect(finder, findsWidgets);

  for (final element in finder.evaluate()) {
    final renderBox = element.renderObject as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    expect(position.dx, greaterThanOrEqualTo(-0.1));

    expect(
      position.dx + renderBox.size.width,
      lessThanOrEqualTo(screenWidth + 0.1),
    );
  }
}

Future<void> verifyRecipeDetailsLayout(
  WidgetTester tester,
  Size size, {
  double textScale = 1.0,
}) async {
  await pumpRecipeDetailsLayout(tester, size, textScale: textScale);

  expect(find.byType(RecipeDetailsScreen), findsOneWidget);
  expect(find.text('Recipe Details'), findsOneWidget);
  expect(find.text('Vegetable Fried Rice'), findsOneWidget);
  expect(tester.takeException(), isNull);

  final sections = [
    find.byType(ServingSizeSelector),
    find.byType(RecipeIngredientsList),
    find.byType(CookingInstructionsList),
  ];

  for (final section in sections) {
    expect(section, findsOneWidget);

    await tester.ensureVisible(section);
    await tester.pumpAndSettle();

    verifyHorizontalBounds(tester, section, size.width);

    expect(tester.takeException(), isNull);
  }

  final lastInstruction = find.text(
    SampleRecipes.featuredRecipes.first.instructions.last,
  );

  await tester.ensureVisible(lastInstruction);
  await tester.pumpAndSettle();

  expect(lastInstruction.hitTestable(), findsOneWidget);
  expect(tester.takeException(), isNull);
}

RecipeModel createResponsivePersonalRecipe({
  required String id,
  required String name,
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

Future<void> verifyMyRecipesLayout(
  WidgetTester tester,
  Size size, {
  double textScale = 1.0,
  bool emptyCollection = false,
}) async {
  await configureScreen(tester, size);

  await tester.pumpWidget(
    buildTestApp(textScale: textScale, includeNavigation: true),
  );

  await tester.pumpAndSettle();

  final myRecipesTab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text('My Recipes'),
  );

  await tester.tap(myRecipesTab);
  await tester.pumpAndSettle();

  final screen = find.byType(MyRecipesScreen);

  expect(screen, findsOneWidget);

  final controller = tester.element(screen).read<MyRecipesController>();

  if (!emptyCollection) {
    controller.addRecipe(
      createResponsivePersonalRecipe(
        id: 'personal_001',
        name: 'Homemade Pancakes',
      ),
    );

    controller.addRecipe(
      createResponsivePersonalRecipe(
        id: 'personal_002',
        name: 'Chicken Fried Rice',
      ),
    );

    await tester.pumpAndSettle();
  }

  expect(find.byType(NavigationBar), findsOneWidget);

  expect(
    find.descendant(of: screen, matching: find.text('My Recipes')),
    findsOneWidget,
  );

  expect(find.text('Add New Recipe'), findsOneWidget);

  expect(tester.takeException(), isNull);

  if (emptyCollection) {
    expect(find.text('No Recipes Yet'), findsOneWidget);
    expect(find.byType(PersonalRecipeCard), findsNothing);

    final emptyAction = find.text('Add Your First Recipe');

    await tester.ensureVisible(emptyAction);
    await tester.pumpAndSettle();

    expect(emptyAction.hitTestable(), findsOneWidget);

    verifyHorizontalBounds(tester, emptyAction, size.width);
  } else {
    final cards = find.byType(PersonalRecipeCard);

    expect(cards, findsNWidgets(2));
    expect(find.text('2 recipes found'), findsOneWidget);

    verifyHorizontalBounds(tester, cards, size.width);

    for (var i = 0; i < 2; i++) {
      final card = cards.at(i);

      for (final action in ['View', 'Edit', 'Delete']) {
        final actionFinder = find.descendant(
          of: card,
          matching: find.text(action),
        );

        await tester.ensureVisible(actionFinder);
        await tester.pumpAndSettle();

        expect(actionFinder.hitTestable(), findsOneWidget);

        verifyHorizontalBounds(tester, actionFinder, size.width);

        expect(tester.takeException(), isNull);
      }
    }
  }

  expect(tester.takeException(), isNull);
}

Future<void> verifyMyIngredientsLayout(
  WidgetTester tester,
  Size size, {
  double textScale = 1.0,
  bool emptyCollection = false,
}) async {
  await configureScreen(tester, size);

  await tester.pumpWidget(
    buildTestApp(textScale: textScale, includeNavigation: true),
  );

  await tester.pumpAndSettle();

  final ingredientsTab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text('Ingredients'),
  );

  await tester.tap(ingredientsTab);
  await tester.pumpAndSettle();

  final screen = find.byType(MyIngredientsScreen);

  expect(screen, findsOneWidget);
  expect(find.text('My Ingredients'), findsOneWidget);

  final context = tester.element(screen);
  final controller = context.read<IngredientsController>();

  if (!emptyCollection) {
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

    controller.addIngredient(
      id: 'ingredient_003',
      name: 'Fresh Organic Green Vegetables',
      quantity: 1.5,
      unit: 'kg',
    );
  }

  await tester.pumpAndSettle();

  expect(tester.takeException(), isNull);

  final addButton = find.widgetWithText(ElevatedButton, 'Add Ingredient');

  expect(addButton, findsOneWidget);

  await tester.ensureVisible(addButton);
  await tester.pumpAndSettle();

  verifyHorizontalBounds(tester, addButton, size.width);

  if (emptyCollection) {
    expect(find.text('No Ingredients Yet'), findsOneWidget);

    expect(find.byType(IngredientCard), findsNothing);

    final emptyAction = find.text('Add Your First Ingredient');

    await tester.ensureVisible(emptyAction);
    await tester.pumpAndSettle();

    expect(emptyAction.hitTestable(), findsOneWidget);

    verifyHorizontalBounds(tester, emptyAction, size.width);
  } else {
    final cards = find.byType(IngredientCard);

    expect(cards, findsNWidgets(3));

    expect(find.text('3 ingredients available'), findsOneWidget);

    verifyHorizontalBounds(tester, cards, size.width);

    for (var index = 0; index < 3; index++) {
      final card = cards.at(index);

      await tester.ensureVisible(card);
      await tester.pumpAndSettle();

      for (final tooltip in ['Edit ingredient', 'Delete ingredient']) {
        final action = find.descendant(
          of: card,
          matching: find.byTooltip(tooltip),
        );

        expect(action, findsOneWidget);

        await tester.ensureVisible(action);
        await tester.pumpAndSettle();

        expect(action.hitTestable(), findsOneWidget);

        verifyHorizontalBounds(tester, action, size.width);

        expect(tester.takeException(), isNull);
      }
    }
  }

  final recommendationButton = find.widgetWithText(
    ElevatedButton,
    'Find Matching Recipes',
  );

  expect(recommendationButton, findsOneWidget);

  await tester.ensureVisible(recommendationButton);
  await tester.pumpAndSettle();

  verifyHorizontalBounds(tester, recommendationButton, size.width);

  final button = tester.widget<ElevatedButton>(recommendationButton);

  if (emptyCollection) {
    expect(button.onPressed, isNull);
  } else {
    expect(button.onPressed, isNotNull);
    expect(recommendationButton.hitTestable(), findsOneWidget);
  }

  expect(tester.takeException(), isNull);
}

void main() {
  group('Responsive Layout Widget Tests', () {
    testWidgets('WT14.1 - Small mobile screen', (tester) async {
      await verifyHomeLayout(tester, const Size(320, 568));
    });

    testWidgets('WT14.2 - Standard mobile screen', (tester) async {
      await verifyHomeLayout(tester, const Size(360, 800));
    });

    testWidgets('WT14.3 - Large mobile screen', (tester) async {
      await verifyHomeLayout(tester, const Size(430, 932));
    });

    testWidgets('WT14.4 - Tablet screen', (tester) async {
      await verifyHomeLayout(tester, const Size(800, 1024));
    });

    testWidgets('WT14.5 - Landscape orientation', (tester) async {
      await verifyHomeLayout(tester, const Size(800, 360));
    });

    testWidgets('WT14.6 - Increased text size', (tester) async {
      await verifyHomeLayout(tester, const Size(360, 800), textScale: 1.3);
    });

    testWidgets('WT14.7 - Accessibility text size', (tester) async {
      await verifyHomeLayout(tester, const Size(360, 800), textScale: 2.0);
    });

    testWidgets('WT14.8 - Equal summary card sizes', (tester) async {
      await configureScreen(tester, const Size(360, 800));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final cards = find.byType(KitchenSummaryCard);

      expect(cards, findsNWidgets(4));

      final firstCardSize = tester.getSize(cards.first);

      for (var i = 1; i < 4; i++) {
        final cardSize = tester.getSize(cards.at(i));

        expect(cardSize.width, closeTo(firstCardSize.width, 0.1));

        expect(cardSize.height, closeTo(firstCardSize.height, 0.1));
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.9 - Navigation Bar layout', (tester) async {
      await configureScreen(tester, const Size(320, 568));

      await tester.pumpWidget(buildTestApp(includeNavigation: true));

      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);

      expect(find.byType(NavigationDestination), findsNWidgets(5));

      final navigationBar = find.byType(NavigationBar);
      final barRect = tester.getRect(navigationBar);

      for (final label in [
        'Home',
        'Recipes',
        'Ingredients',
        'Favourites',
        'My Recipes',
      ]) {
        final labelFinder = find.descendant(
          of: navigationBar,
          matching: find.text(label),
        );

        expect(labelFinder, findsOneWidget);

        final labelRect = tester.getRect(labelFinder);

        expect(labelRect.left, greaterThanOrEqualTo(barRect.left));

        expect(labelRect.right, lessThanOrEqualTo(barRect.right));
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.10 - Recipe Collection small mobile', (tester) async {
      await verifyRecipeCollectionLayout(tester, const Size(320, 568));
    });

    testWidgets('WT14.11 - Recipe Collection standard mobile', (tester) async {
      await verifyRecipeCollectionLayout(tester, const Size(360, 800));
    });

    testWidgets('WT14.12 - Recipe Collection large mobile', (tester) async {
      await verifyRecipeCollectionLayout(tester, const Size(430, 932));
    });

    testWidgets('WT14.13 - Recipe Collection tablet', (tester) async {
      await verifyRecipeCollectionLayout(tester, const Size(800, 1024));
    });

    testWidgets('WT14.14 - Recipe Collection landscape', (tester) async {
      await verifyRecipeCollectionLayout(tester, const Size(800, 360));
    });

    testWidgets('WT14.15 - Recipe Collection increased text size', (
      tester,
    ) async {
      await verifyRecipeCollectionLayout(
        tester,
        const Size(360, 800),
        textScale: 1.3,
      );
    });

    testWidgets('WT14.16 - Recipe Collection accessibility text size', (
      tester,
    ) async {
      await verifyRecipeCollectionLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
      );
    });

    testWidgets('WT14.17 - Recipe Collection wide tablet', (tester) async {
      await verifyRecipeCollectionLayout(tester, const Size(1200, 900));
    });

    testWidgets('WT14.18 - Recipe Collection responsive empty state', (
      tester,
    ) async {
      await configureScreen(tester, const Size(320, 568));

      await tester.pumpWidget(buildTestApp(includeNavigation: true));

      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Recipes'),
        ),
      );

      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Pizza');
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);

      await tester.ensureVisible(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.text('Clear filters'),
        ),
      );

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.19 - Recipe Collection responsive filter layout', (
      tester,
    ) async {
      await configureScreen(tester, const Size(320, 568));

      await tester.pumpWidget(buildTestApp(includeNavigation: true));

      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Recipes'),
        ),
      );

      await tester.pumpAndSettle();

      final difficultyFinder = find.byType(DropdownButtonFormField<String>);

      final timeFinder = find.byType(DropdownButtonFormField<int>);

      final difficultyRect = tester.getRect(difficultyFinder);
      final timeRect = tester.getRect(timeFinder);

      expect(timeRect.top, greaterThanOrEqualTo(difficultyRect.bottom));

      expect(difficultyRect.left, greaterThanOrEqualTo(0));

      expect(timeRect.right, lessThanOrEqualTo(320));

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.20 - Recipe Details small mobile', (tester) async {
      await verifyRecipeDetailsLayout(tester, const Size(320, 568));
    });

    testWidgets('WT14.21 - Recipe Details standard mobile', (tester) async {
      await verifyRecipeDetailsLayout(tester, const Size(360, 800));
    });

    testWidgets('WT14.22 - Recipe Details large mobile', (tester) async {
      await verifyRecipeDetailsLayout(tester, const Size(430, 932));
    });

    testWidgets('WT14.23 - Recipe Details tablet', (tester) async {
      await verifyRecipeDetailsLayout(tester, const Size(800, 1024));
    });

    testWidgets('WT14.24 - Recipe Details landscape', (tester) async {
      await verifyRecipeDetailsLayout(tester, const Size(800, 360));
    });

    testWidgets('WT14.25 - Recipe Details increased text size', (tester) async {
      await verifyRecipeDetailsLayout(
        tester,
        const Size(360, 800),
        textScale: 1.3,
      );
    });

    testWidgets('WT14.26 - Recipe Details accessibility text size', (
      tester,
    ) async {
      await verifyRecipeDetailsLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
      );
    });

    testWidgets('WT14.27 - Serving controls on small mobile', (tester) async {
      await pumpRecipeDetailsLayout(tester, const Size(320, 568));

      final increaseButton = find.byTooltip('Increase servings');
      final decreaseButton = find.byTooltip('Decrease servings');

      await tester.ensureVisible(increaseButton);
      await tester.pumpAndSettle();

      expect(increaseButton.hitTestable(), findsOneWidget);

      verifyHorizontalBounds(tester, increaseButton, 320);

      verifyHorizontalBounds(tester, decreaseButton, 320);

      await tester.tap(increaseButton);
      await tester.pumpAndSettle();

      final increasedSelector = tester.widget<ServingSizeSelector>(
        find.byType(ServingSizeSelector),
      );

      expect(increasedSelector.servings, 3);

      await tester.ensureVisible(decreaseButton);
      await tester.pumpAndSettle();

      await tester.tap(decreaseButton);
      await tester.pumpAndSettle();

      final restoredSelector = tester.widget<ServingSizeSelector>(
        find.byType(ServingSizeSelector),
      );

      expect(restoredSelector.servings, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.28 - Ingredients layout with large text', (tester) async {
      await pumpRecipeDetailsLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
      );

      final ingredientsSection = find.byType(RecipeIngredientsList);

      expect(ingredientsSection, findsOneWidget);

      final recipe = SampleRecipes.featuredRecipes.first;

      for (final ingredient in recipe.ingredients) {
        final ingredientFinder = find.descendant(
          of: ingredientsSection,
          matching: find.text(ingredient.name),
        );

        expect(ingredientFinder, findsOneWidget);

        await tester.ensureVisible(ingredientFinder);
        await tester.pumpAndSettle();

        expect(ingredientFinder.hitTestable(), findsOneWidget);

        verifyHorizontalBounds(tester, ingredientFinder, 360);

        expect(tester.takeException(), isNull);
      }

      final ingredientTexts = find.descendant(
        of: ingredientsSection,
        matching: find.byType(Text),
      );

      verifyHorizontalBounds(tester, ingredientTexts, 360);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.29 - Cooking instructions with large text', (
      tester,
    ) async {
      await pumpRecipeDetailsLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
      );

      final instructionsSection = find.byType(CookingInstructionsList);

      expect(instructionsSection, findsOneWidget);

      final recipe = SampleRecipes.featuredRecipes.first;

      for (final instruction in recipe.instructions) {
        final instructionFinder = find.descendant(
          of: instructionsSection,
          matching: find.text(instruction),
        );

        expect(instructionFinder, findsOneWidget);

        await tester.ensureVisible(instructionFinder);
        await tester.pumpAndSettle();

        expect(instructionFinder.hitTestable(), findsOneWidget);

        verifyHorizontalBounds(tester, instructionFinder, 360);

        expect(tester.takeException(), isNull);
      }

      final instructionCards = find.descendant(
        of: instructionsSection,
        matching: find.byType(Card),
      );

      expect(instructionCards, findsNWidgets(recipe.instructions.length));

      verifyHorizontalBounds(tester, instructionCards, 360);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT14.30 - My Recipes small mobile', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(320, 568));
    });

    testWidgets('WT14.31 - My Recipes standard mobile', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(360, 800));
    });

    testWidgets('WT14.32 - My Recipes large mobile', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(430, 932));
    });

    testWidgets('WT14.33 - My Recipes tablet', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(800, 1024));
    });

    testWidgets('WT14.34 - My Recipes landscape', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(800, 360));
    });

    testWidgets('WT14.35 - My Recipes increased text size', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(360, 800), textScale: 1.3);
    });

    testWidgets('WT14.36 - My Recipes accessibility text size', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(360, 800), textScale: 2.0);
    });

    testWidgets('WT14.37 - My Recipes wide tablet', (tester) async {
      await verifyMyRecipesLayout(tester, const Size(1200, 900));
    });

    testWidgets('WT14.38 - My Recipes responsive empty state', (tester) async {
      await verifyMyRecipesLayout(
        tester,
        const Size(320, 568),
        emptyCollection: true,
      );
    });

    testWidgets('WT14.39 - My Recipes empty state with large text', (
      tester,
    ) async {
      await verifyMyRecipesLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
        emptyCollection: true,
      );
    });

    testWidgets('WT14.40 - My Ingredients small mobile', (tester) async {
      await verifyMyIngredientsLayout(tester, const Size(320, 568));
    });

    testWidgets('WT14.41 - My Ingredients standard mobile', (tester) async {
      await verifyMyIngredientsLayout(tester, const Size(360, 800));
    });

    testWidgets('WT14.42 - My Ingredients large mobile', (tester) async {
      await verifyMyIngredientsLayout(tester, const Size(430, 932));
    });

    testWidgets('WT14.43 - My Ingredients tablet', (tester) async {
      await verifyMyIngredientsLayout(tester, const Size(800, 1024));
    });

    testWidgets('WT14.44 - My Ingredients landscape', (tester) async {
      await verifyMyIngredientsLayout(tester, const Size(800, 360));
    });

    testWidgets('WT14.45 - My Ingredients increased text size', (tester) async {
      await verifyMyIngredientsLayout(
        tester,
        const Size(360, 800),
        textScale: 1.3,
      );
    });

    testWidgets('WT14.46 - My Ingredients accessibility text size', (
      tester,
    ) async {
      await verifyMyIngredientsLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
      );
    });

    testWidgets('WT14.47 - My Ingredients wide tablet', (tester) async {
      await verifyMyIngredientsLayout(tester, const Size(1200, 900));
    });

    testWidgets('WT14.48 - My Ingredients responsive empty state', (
      tester,
    ) async {
      await verifyMyIngredientsLayout(
        tester,
        const Size(320, 568),
        emptyCollection: true,
      );
    });

    testWidgets('WT14.49 - My Ingredients empty state with large text', (
      tester,
    ) async {
      await verifyMyIngredientsLayout(
        tester,
        const Size(360, 800),
        textScale: 2.0,
        emptyCollection: true,
      );
    });
  });
}
