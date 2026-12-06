import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/widgets/recipe/recipe_ingredients_list.dart';

void main() {
  RecipeIngredientModel createIngredient({
    String name = 'Cooked rice',
    double quantity = 2.0,
    String unit = 'cups',
  }) {
    return RecipeIngredientModel(
      name: name,
      normalizedName: name.toLowerCase(),
      quantity: quantity,
      unit: unit,
    );
  }

  Future<void> pumpIngredients(
    WidgetTester tester,
    List<RecipeIngredientModel> ingredients,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RecipeIngredientsList(ingredients: ingredients),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('Recipe Ingredients List Widget Tests', () {
    testWidgets('WT17.1 - Displays ingredients heading', (tester) async {
      await pumpIngredients(tester, [createIngredient()]);

      expect(find.text('Ingredients'), findsOneWidget);
    });

    testWidgets('WT17.2 - Displays ingredient name', (tester) async {
      await pumpIngredients(tester, [createIngredient()]);

      expect(find.text('Cooked rice'), findsOneWidget);
    });

    testWidgets('WT17.3 - Displays quantity and unit', (tester) async {
      await pumpIngredients(tester, [createIngredient()]);

      expect(find.text('2 cups'), findsOneWidget);
    });

    testWidgets('WT17.4 - Displays multiple ingredients', (tester) async {
      await pumpIngredients(tester, [
        createIngredient(),
        createIngredient(name: 'Carrot', quantity: 1, unit: 'piece'),
        createIngredient(name: 'Salt', quantity: 0.5, unit: 'tsp'),
      ]);

      expect(find.text('Cooked rice'), findsOneWidget);
      expect(find.text('Carrot'), findsOneWidget);
      expect(find.text('Salt'), findsOneWidget);
    });

    testWidgets('WT17.5 - Displays integer quantities without decimals', (
      tester,
    ) async {
      await pumpIngredients(tester, [createIngredient(quantity: 4.0)]);

      expect(find.text('4 cups'), findsOneWidget);
      expect(find.text('4.00 cups'), findsNothing);
    });

    testWidgets('WT17.6 - Removes trailing decimal zero', (tester) async {
      await pumpIngredients(tester, [createIngredient(quantity: 1.50)]);

      expect(find.text('1.5 cups'), findsOneWidget);
    });

    testWidgets('WT17.7 - Displays two decimal places', (tester) async {
      await pumpIngredients(tester, [createIngredient(quantity: 0.25)]);

      expect(find.text('0.25 cups'), findsOneWidget);
    });

    testWidgets('WT17.8 - Rounds recurring decimal quantities', (tester) async {
      await pumpIngredients(tester, [createIngredient(quantity: 1.333333)]);

      expect(find.text('1.33 cups'), findsOneWidget);
    });

    testWidgets('WT17.9 - Rounds decimal quantities upward', (tester) async {
      await pumpIngredients(tester, [createIngredient(quantity: 2.666667)]);

      expect(find.text('2.67 cups'), findsOneWidget);
    });

    testWidgets('WT17.10 - Displays very small positive quantities', (
      tester,
    ) async {
      await pumpIngredients(tester, [createIngredient(quantity: 0.004)]);

      expect(find.text('<0.01 cups'), findsOneWidget);
    });

    testWidgets('WT17.11 - Displays minimum two-decimal quantity', (
      tester,
    ) async {
      await pumpIngredients(tester, [createIngredient(quantity: 0.01)]);

      expect(find.text('0.01 cups'), findsOneWidget);
    });

    testWidgets('WT17.12 - Displays large ingredient quantities', (
      tester,
    ) async {
      await pumpIngredients(tester, [
        createIngredient(name: 'Pasta', quantity: 1200, unit: 'g'),
      ]);

      expect(find.text('1200 g'), findsOneWidget);
    });

    testWidgets('WT17.13 - Preserves measurement units', (tester) async {
      await pumpIngredients(tester, [
        createIngredient(name: 'Oil', quantity: 2, unit: 'tbsp'),
        createIngredient(name: 'Salt', quantity: 0.5, unit: 'tsp'),
        createIngredient(name: 'Pasta', quantity: 200, unit: 'g'),
      ]);

      expect(find.text('2 tbsp'), findsOneWidget);
      expect(find.text('0.5 tsp'), findsOneWidget);
      expect(find.text('200 g'), findsOneWidget);
    });

    testWidgets('WT17.14 - Displays empty ingredients message', (tester) async {
      await pumpIngredients(tester, []);

      expect(find.text('No ingredients available.'), findsOneWidget);
    });

    testWidgets('WT17.15 - Displays heading for empty list', (tester) async {
      await pumpIngredients(tester, []);

      expect(find.text('Ingredients'), findsOneWidget);
    });

    testWidgets('WT17.16 - Does not show empty message with ingredients', (
      tester,
    ) async {
      await pumpIngredients(tester, [createIngredient()]);

      expect(find.text('No ingredients available.'), findsNothing);
    });

    testWidgets('WT17.17 - Displays one icon per ingredient', (tester) async {
      await pumpIngredients(tester, [
        createIngredient(),
        createIngredient(name: 'Carrot'),
        createIngredient(name: 'Salt'),
      ]);

      expect(find.byIcon(Icons.check_circle_outline), findsNWidgets(3));
    });

    testWidgets('WT17.18 - Displays no ingredient icons for empty list', (
      tester,
    ) async {
      await pumpIngredients(tester, []);

      expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    });

    testWidgets('WT17.19 - Displays dividers between ingredients', (
      tester,
    ) async {
      await pumpIngredients(tester, [
        createIngredient(),
        createIngredient(name: 'Carrot'),
        createIngredient(name: 'Salt'),
      ]);

      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('WT17.20 - Does not display divider for one ingredient', (
      tester,
    ) async {
      await pumpIngredients(tester, [createIngredient()]);

      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('WT17.21 - Preserves ingredient order', (tester) async {
      await pumpIngredients(tester, [
        createIngredient(name: 'Carrot'),
        createIngredient(name: 'Oil'),
        createIngredient(name: 'Salt'),
      ]);

      final carrotPosition = tester.getTopLeft(find.text('Carrot'));

      final oilPosition = tester.getTopLeft(find.text('Oil'));

      final saltPosition = tester.getTopLeft(find.text('Salt'));

      expect(carrotPosition.dy, lessThan(oilPosition.dy));
      expect(oilPosition.dy, lessThan(saltPosition.dy));
    });

    testWidgets('WT17.22 - Preserves original ingredient quantity', (
      tester,
    ) async {
      final ingredient = createIngredient(quantity: 1.333333);

      await pumpIngredients(tester, [ingredient]);

      expect(find.text('1.33 cups'), findsOneWidget);
      expect(ingredient.quantity, 1.333333);
    });

    testWidgets('WT17.23 - Displays long ingredient names', (tester) async {
      const longName =
          'Freshly chopped mixed vegetables and green bell peppers';

      await pumpIngredients(tester, [createIngredient(name: longName)]);

      expect(find.text(longName), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT17.24 - Displays updated ingredient quantities', (
      tester,
    ) async {
      await pumpIngredients(tester, [createIngredient(quantity: 2)]);

      expect(find.text('2 cups'), findsOneWidget);

      await pumpIngredients(tester, [createIngredient(quantity: 4)]);

      expect(find.text('4 cups'), findsOneWidget);
      expect(find.text('2 cups'), findsNothing);
    });

    testWidgets('WT17.25 - Renders without exceptions', (tester) async {
      await pumpIngredients(tester, [
        createIngredient(),
        createIngredient(name: 'Carrot', quantity: 1, unit: 'piece'),
        createIngredient(name: 'Salt', quantity: 0.5, unit: 'tsp'),
      ]);

      expect(tester.takeException(), isNull);
    });
  });
}
