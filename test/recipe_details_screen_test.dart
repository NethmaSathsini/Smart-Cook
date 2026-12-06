import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/data/sample_recipes.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';
import 'package:smart_cook/widgets/recipe/serving_size_selector.dart';
import 'package:smart_cook/widgets/recipe/recipe_ingredients_list.dart';
import 'package:smart_cook/widgets/recipe/cooking_instructions_list.dart';

void main() {
  final friedRice = SampleRecipes.featuredRecipes.first;
  final pasta = SampleRecipes.featuredRecipes[1];

  final increaseButton = find.byTooltip('Increase servings');
  final decreaseButton = find.byTooltip('Decrease servings');
  final resetButton = find.text('Reset serving size');

  Future<void> pumpScreen(WidgetTester tester, {RecipeModel? recipe}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: RecipeDetailsScreen(recipe: recipe ?? friedRice),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> tapControl(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  ServingSizeSelector getSelector(WidgetTester tester) {
    return tester.widget<ServingSizeSelector>(find.byType(ServingSizeSelector));
  }

  RecipeIngredientsList getIngredients(WidgetTester tester) {
    return tester.widget<RecipeIngredientsList>(
      find.byType(RecipeIngredientsList),
    );
  }

  group('Recipe Details Screen Widget Tests', () {
    testWidgets('WT16.1 - Displays screen title', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Recipe Details'), findsOneWidget);
    });

    testWidgets('WT16.2 - Displays selected recipe name', (tester) async {
      await pumpScreen(tester);

      expect(find.text(friedRice.name), findsOneWidget);
    });

    testWidgets('WT16.3 - Displays recipe description', (tester) async {
      await pumpScreen(tester);

      expect(find.text(friedRice.description), findsOneWidget);
    });

    testWidgets('WT16.4 - Displays recipe category', (tester) async {
      await pumpScreen(tester);

      expect(find.text(friedRice.category), findsOneWidget);
    });

    testWidgets('WT16.5 - Displays recipe difficulty', (tester) async {
      await pumpScreen(tester);

      expect(find.text(friedRice.difficulty), findsOneWidget);
    });

    testWidgets('WT16.6 - Displays missing image placeholder', (tester) async {
      await pumpScreen(tester);

      expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
    });

    testWidgets('WT16.7 - Displays preparation time', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Prep Time'), findsOneWidget);
      expect(find.text('10 min'), findsOneWidget);
    });

    testWidgets('WT16.8 - Displays cooking time', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Cook Time'), findsOneWidget);
      expect(find.text('15 min'), findsOneWidget);
    });

    testWidgets('WT16.9 - Displays total time', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Total Time'), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
    });

    testWidgets('WT16.10 - Displays serving size selector', (tester) async {
      await pumpScreen(tester);

      expect(find.byType(ServingSizeSelector), findsOneWidget);
    });

    testWidgets('WT16.11 - Displays original serving size', (tester) async {
      await pumpScreen(tester);

      expect(getSelector(tester).servings, 2);
    });

    testWidgets('WT16.12 - Increases serving size', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);

      expect(getSelector(tester).servings, 3);
    });

    testWidgets('WT16.13 - Decreases serving size', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, decreaseButton);

      expect(getSelector(tester).servings, 1);
    });

    testWidgets('WT16.14 - Disables decrease at minimum', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, decreaseButton);

      final button = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Decrease servings',
        ),
      );

      expect(getSelector(tester).servings, 1);
      expect(button.onPressed, isNull);
    });

    testWidgets('WT16.15 - Disables increase at maximum', (tester) async {
      await pumpScreen(tester);

      for (int i = 0; i < 10; i++) {
        await tapControl(tester, increaseButton);
      }

      final button = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Increase servings',
        ),
      );

      expect(getSelector(tester).servings, 12);
      expect(button.onPressed, isNull);
    });

    testWidgets('WT16.16 - Displays ingredients list', (tester) async {
      await pumpScreen(tester);

      expect(find.byType(RecipeIngredientsList), findsOneWidget);

      expect(
        getIngredients(tester).ingredients.length,
        friedRice.ingredients.length,
      );
    });

    testWidgets('WT16.17 - Displays original ingredient quantities', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        getIngredients(tester).ingredients.map((item) => item.quantity),
        orderedEquals(friedRice.ingredients.map((item) => item.quantity)),
      );
    });

    testWidgets('WT16.18 - Updates quantities when servings increase', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);

      expect(
        getIngredients(tester).ingredients.first.quantity,
        closeTo(3.0, 0.000001),
      );
    });

    testWidgets('WT16.19 - Updates quantities when servings decrease', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapControl(tester, decreaseButton);

      expect(
        getIngredients(tester).ingredients.first.quantity,
        closeTo(1.0, 0.000001),
      );
    });

    testWidgets('WT16.20 - Updates displayed ingredient text', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);

      expect(
        find.descendant(
          of: find.byType(RecipeIngredientsList),
          matching: find.text('3 cups'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('WT16.21 - Reset button is initially hidden', (tester) async {
      await pumpScreen(tester);

      expect(resetButton, findsNothing);
    });

    testWidgets('WT16.22 - Shows reset button after changes', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);

      expect(resetButton, findsOneWidget);
    });

    testWidgets('WT16.23 - Reset restores original servings', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);
      await tapControl(tester, increaseButton);
      await tapControl(tester, resetButton);

      expect(getSelector(tester).servings, 2);
    });

    testWidgets('WT16.24 - Reset restores ingredient quantities', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);
      await tapControl(tester, resetButton);

      expect(
        getIngredients(tester).ingredients.map((item) => item.quantity),
        orderedEquals(friedRice.ingredients.map((item) => item.quantity)),
      );
    });

    testWidgets('WT16.25 - Hides reset button after reset', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);
      await tapControl(tester, resetButton);

      expect(resetButton, findsNothing);
    });

    testWidgets('WT16.26 - Hides reset after manual restoration', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);
      await tapControl(tester, decreaseButton);

      expect(getSelector(tester).servings, 2);
      expect(resetButton, findsNothing);
    });

    testWidgets('WT16.27 - Displays cooking instructions', (tester) async {
      await pumpScreen(tester);

      expect(find.byType(CookingInstructionsList), findsOneWidget);

      final instructions = tester.widget<CookingInstructionsList>(
        find.byType(CookingInstructionsList),
      );

      expect(instructions.instructions, orderedEquals(friedRice.instructions));
    });

    testWidgets('WT16.28 - Cooking times remain unchanged', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);

      expect(find.text('10 min'), findsOneWidget);
      expect(find.text('15 min'), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
    });

    testWidgets('WT16.29 - Cooking instructions remain unchanged', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);

      final instructions = tester.widget<CookingInstructionsList>(
        find.byType(CookingInstructionsList),
      );

      expect(instructions.instructions, orderedEquals(friedRice.instructions));
    });

    testWidgets('WT16.30 - Displays favourite button', (tester) async {
      await pumpScreen(tester);

      expect(find.byTooltip('Add to favourites'), findsOneWidget);
    });

    testWidgets('WT16.31 - Displays temporary favourite message', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.tap(find.byTooltip('Add to favourites'));

      await tester.pumpAndSettle();

      expect(
        find.text('Favourite functionality will be available soon.'),
        findsOneWidget,
      );
    });

    testWidgets('WT16.32 - Displays correct pasta recipe data', (tester) async {
      await pumpScreen(tester, recipe: pasta);

      expect(find.text(pasta.name), findsOneWidget);
      expect(find.text(pasta.category), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      expect(find.text('30 min'), findsOneWidget);

      expect(
        getIngredients(tester).ingredients.length,
        pasta.ingredients.length,
      );
    });

    testWidgets('WT16.33 - Adjusts pasta ingredient quantities', (
      tester,
    ) async {
      await pumpScreen(tester, recipe: pasta);

      await tapControl(tester, increaseButton);
      await tapControl(tester, increaseButton);

      final pastaIngredient = getIngredients(tester).ingredients
          .firstWhere((item) => item.normalizedName == 'pasta');

      expect(pastaIngredient.quantity, 400.0);
    });

    testWidgets('WT16.34 - Scrolls to cooking instructions', (tester) async {
      await pumpScreen(tester);

      final lastInstruction = find.text(friedRice.instructions.last);

      await tester.ensureVisible(lastInstruction);
      await tester.pumpAndSettle();

      expect(lastInstruction.hitTestable(), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT16.35 - Preserves original recipe data', (tester) async {
      await pumpScreen(tester);

      await tapControl(tester, increaseButton);
      await tapControl(tester, increaseButton);

      expect(friedRice.servings, 2);
      expect(friedRice.ingredients.first.quantity, 2.0);
    });

    testWidgets('WT16.36 - Returns to previous screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              RecipeDetailsScreen(recipe: friedRice),
                        ),
                      );
                    },
                    child: const Text('Open Recipe'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Recipe'));
      await tester.pumpAndSettle();

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Open Recipe'), findsOneWidget);
      expect(find.byType(RecipeDetailsScreen), findsNothing);
    });

    testWidgets('WT16.37 - Reopening recipe resets serving state', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              RecipeDetailsScreen(recipe: friedRice),
                        ),
                      );
                    },
                    child: const Text('Open Recipe'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Recipe'));
      await tester.pumpAndSettle();

      await tapControl(tester, increaseButton);

      expect(getSelector(tester).servings, 3);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Recipe'));
      await tester.pumpAndSettle();

      expect(getSelector(tester).servings, 2);
      expect(resetButton, findsNothing);
    });

    testWidgets('WT16.38 - Renders without exceptions', (tester) async {
      await pumpScreen(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
