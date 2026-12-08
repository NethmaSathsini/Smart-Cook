import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/controllers/recommendations_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/ingredients/my_ingredients_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/views/recommendations/recommendations_screen.dart';
import 'package:smart_cook/widgets/recipe/recommendation_card.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(800, 1200),
  double textScale = 1.0,
}) async {
  await tester.binding.setSurfaceSize(size);

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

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
      home: const MainNavigationScreen(),
    ),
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

IngredientsController getIngredientsController(WidgetTester tester) {
  return tester
      .element(find.byType(MyIngredientsScreen, skipOffstage: false))
      .read<IngredientsController>();
}

MyRecipesController getMyRecipesController(WidgetTester tester) {
  return tester
      .element(find.byType(HomeScreen, skipOffstage: false))
      .read<MyRecipesController>();
}

RecommendationsController getRecommendationsController(WidgetTester tester) {
  return tester
      .element(find.byType(RecommendationsScreen))
      .read<RecommendationsController>();
}

void addIngredients(WidgetTester tester, List<String> names) {
  final controller = getIngredientsController(tester);

  for (var i = 0; i < names.length; i++) {
    controller.addIngredient(
      id: 'ingredient_$i',
      name: names[i],
      quantity: 100,
      unit: 'g',
    );
  }
}

Future<void> openFromHome(WidgetTester tester) async {
  final home = tester.widget<HomeScreen>(find.byType(HomeScreen));

  expect(home.onFindRecipes, isNotNull);

  home.onFindRecipes!();

  await tester.pumpAndSettle();

  expect(find.byType(RecommendationsScreen), findsOneWidget);
}

Future<void> openFromIngredients(WidgetTester tester) async {
  final button = find.descendant(
    of: find.byType(MyIngredientsScreen),
    matching: find.text('Find Matching Recipes'),
  );

  await tapVisible(tester, button);

  expect(find.byType(RecommendationsScreen), findsOneWidget);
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
      RecipeIngredientModel(
        name: 'Salt',
        normalizedName: 'salt',
        quantity: 1,
        unit: 'pinch',
      ),
    ],
    instructions: const ['Heat the oil.', 'Fry the egg and add salt.'],
  );
}

void main() {
  group('Recommendations Navigation Integration Tests', () {
    testWidgets('RNI01 - Opens recommendations from Home', (tester) async {
      await pumpApp(tester);
      await openFromHome(tester);

      expect(find.text('Recommendations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RNI02 - Handles empty kitchen from Home', (tester) async {
      await pumpApp(tester);
      await openFromHome(tester);

      final controller = getRecommendationsController(tester);

      expect(controller.availableIngredientCount, 0);
      expect(controller.recommendationCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RNI03 - Opens recommendations from ingredients', (
      tester,
    ) async {
      await pumpApp(tester);
      await selectTab(tester, 'Ingredients');

      addIngredients(tester, ['Carrot', 'Oil']);
      await tester.pumpAndSettle();

      await openFromIngredients(tester);

      expect(find.text('2 Available Ingredients'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RNI04 - Uses shared available ingredients', (tester) async {
      await pumpApp(tester);

      addIngredients(tester, ['Cooked Rice', 'Carrot', 'Oil', 'Salt']);

      await tester.pumpAndSettle();
      await openFromHome(tester);

      final controller = getRecommendationsController(tester);

      expect(controller.availableIngredientCount, 4);
      expect(
        controller.availableIngredientNames,
        containsAll(['cooked rice', 'carrot', 'oil', 'salt']),
      );
    });

    testWidgets('RNI05 - Generates default recipe recommendations', (
      tester,
    ) async {
      await pumpApp(tester);

      addIngredients(tester, ['Cooked Rice', 'Carrot', 'Oil', 'Salt']);

      await tester.pumpAndSettle();
      await openFromHome(tester);

      final controller = getRecommendationsController(tester);

      expect(controller.recommendationCount, 2);

      expect(
        controller.recommendations.first.recipe.name,
        'Vegetable Fried Rice',
      );

      expect(controller.recommendations.first.matchPercentage, 80);

      expect(controller.recommendations.last.matchPercentage, 50);
    });

    testWidgets('RNI06 - Includes personal recipes', (tester) async {
      await pumpApp(tester);

      addIngredients(tester, ['Egg', 'Oil', 'Salt']);

      getMyRecipesController(tester).addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();
      await openFromHome(tester);

      final controller = getRecommendationsController(tester);

      final result = controller.recommendations.first;

      expect(result.recipe.name, 'Simple Fried Egg');
      expect(result.recipe.isPersonal, isTrue);
      expect(result.matchPercentage, 100);
    });

    testWidgets('RNI07 - Returns to Home after closing', (tester) async {
      await pumpApp(tester);
      await openFromHome(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);

      final navigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );

      expect(navigation.selectedIndex, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RNI08 - Returns to Ingredients after closing', (tester) async {
      await pumpApp(tester);
      await selectTab(tester, 'Ingredients');

      addIngredients(tester, ['Oil']);
      await tester.pumpAndSettle();

      await openFromIngredients(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(MyIngredientsScreen), findsOneWidget);

      final navigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );

      expect(navigation.selectedIndex, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RNI09 - Uses latest ingredients when reopened', (
      tester,
    ) async {
      await pumpApp(tester);

      addIngredients(tester, ['Oil']);
      await tester.pumpAndSettle();

      await openFromHome(tester);

      expect(getRecommendationsController(tester).availableIngredientCount, 1);

      await tester.pageBack();
      await tester.pumpAndSettle();

      getIngredientsController(tester).addIngredient(
        id: 'ingredient_extra',
        name: 'Salt',
        quantity: 10,
        unit: 'g',
      );

      await tester.pumpAndSettle();
      await openFromHome(tester);

      expect(getRecommendationsController(tester).availableIngredientCount, 2);
    });

    testWidgets('RNI10 - Excludes deleted personal recipes', (tester) async {
      await pumpApp(tester);

      addIngredients(tester, ['Egg', 'Oil', 'Salt']);

      final personalController = getMyRecipesController(tester);

      personalController.addRecipe(createPersonalRecipe());

      await tester.pumpAndSettle();
      await openFromHome(tester);

      expect(
        getRecommendationsController(tester).recommendations
            .any((result) => result.recipe.isPersonal),
        isTrue,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();

      personalController.deleteRecipe('personal_001');

      await tester.pumpAndSettle();
      await openFromHome(tester);

      expect(
        getRecommendationsController(tester).recommendations
            .any((result) => result.recipe.isPersonal),
        isFalse,
      );
    });

    testWidgets('RNI11 - Ignores recipe collection search filters', (
      tester,
    ) async {
      await pumpApp(tester);

      addIngredients(tester, ['Oil', 'Salt']);

      await tester.pumpAndSettle();
      await selectTab(tester, 'Recipes');

      await tester.enterText(find.byType(TextField), 'Pizza');

      await tester.pumpAndSettle();

      expect(find.text('No Recipes Found'), findsOneWidget);

      await selectTab(tester, 'Home');
      await openFromHome(tester);

      expect(getRecommendationsController(tester).recommendationCount, 2);
    });

    testWidgets('RNI12 - Resets match filter when reopened', (tester) async {
      await pumpApp(tester);

      addIngredients(tester, ['Oil', 'Salt']);
      await tester.pumpAndSettle();

      await openFromHome(tester);

      getRecommendationsController(tester).updateFilter('Low Match');

      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      await openFromHome(tester);

      expect(
        getRecommendationsController(tester).selectedFilter,
        'All Matches',
      );
    });
  });

  group('Recommendations Responsive Integration Tests', () {
    final sizes = <String, Size>{
      'Small mobile': const Size(320, 568),
      'Standard mobile': const Size(360, 800),
      'Tablet': const Size(800, 1024),
      'Landscape': const Size(800, 360),
    };

    for (final entry in sizes.entries) {
      testWidgets('RNI - ${entry.key} layout', (tester) async {
        await pumpApp(tester, size: entry.value);

        addIngredients(tester, ['Cooked Rice', 'Carrot', 'Oil', 'Salt']);

        await tester.pumpAndSettle();
        await openFromHome(tester);

        final cards = find.byType(RecommendationCard);

        final scrollable = find.descendant(
          of: find.byType(RecommendationsScreen),
          matching: find.byType(Scrollable),
        );

        await tester.scrollUntilVisible(cards, 200, scrollable: scrollable);

        await tester.pumpAndSettle();

        expect(cards, findsWidgets);

        final rect = tester.getRect(cards.first);

        expect(rect.left, greaterThanOrEqualTo(-0.1));
        expect(rect.right, lessThanOrEqualTo(entry.value.width + 0.1));

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('RNI17 - Increased text size', (tester) async {
      await pumpApp(tester, size: const Size(360, 800), textScale: 1.5);

      addIngredients(tester, ['Oil', 'Salt']);
      await tester.pumpAndSettle();

      await openFromHome(tester);

      final buttons = find.text('View Recipe');

      final scrollable = find.descendant(
        of: find.byType(RecommendationsScreen),
        matching: find.byType(Scrollable),
      );

      await tester.scrollUntilVisible(buttons, 200, scrollable: scrollable);

      await tester.pumpAndSettle();

      expect(buttons.hitTestable(), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
