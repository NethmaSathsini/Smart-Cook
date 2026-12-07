import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/views/ingredients/my_ingredients_screen.dart';
import 'package:smart_cook/widgets/ingredient/add_edit_ingredient_dialog.dart';
import 'package:smart_cook/widgets/ingredient/ingredient_card.dart';

void main() {
  late IngredientsController controller;

  setUp(() {
    controller = IngredientsController();
  });

  tearDown(() {
    controller.dispose();
  });

  void addSampleIngredients() {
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
      name: 'Red Onion',
      quantity: 2,
      unit: 'piece',
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    VoidCallback? onFindRecipes,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: MyIngredientsScreen(onFindRecipes: onFindRecipes),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Finder findCard(String name) {
    return find.byWidgetPredicate(
      (widget) => widget is IngredientCard && widget.ingredient.name == name,
    );
  }

  Finder findField(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
  }

  Finder findSearchField() {
    return find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Search ingredients...',
    );
  }

  Finder findRecommendationButton() {
    return find.widgetWithText(ElevatedButton, 'Find Matching Recipes');
  }

  Future<void> tapWidget(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    final field = findSearchField();

    await tester.ensureVisible(field);
    await tester.enterText(field, query);
    await tester.pumpAndSettle();
  }

  Future<void> openAddDialog(WidgetTester tester) async {
    await tapWidget(
      tester,
      find.widgetWithText(ElevatedButton, 'Add Ingredient'),
    );
  }

  Future<void> fillIngredientForm(
    WidgetTester tester, {
    required String name,
    required String quantity,
  }) async {
    final nameField = findField('Ingredient Name');
    final quantityField = findField('Quantity');

    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, name);

    await tester.ensureVisible(quantityField);
    await tester.enterText(quantityField, quantity);

    await tester.pumpAndSettle();
  }

  Future<void> submitIngredient(WidgetTester tester, String label) async {
    await tapWidget(
      tester,
      find.descendant(
        of: find.byType(AddEditIngredientDialog),
        matching: find.widgetWithText(ElevatedButton, label),
      ),
    );
  }

  Future<void> openEditDialog(WidgetTester tester, String name) async {
    await tapWidget(
      tester,
      find.descendant(
        of: findCard(name),
        matching: find.byTooltip('Edit ingredient'),
      ),
    );
  }

  Future<void> openDeleteDialog(WidgetTester tester, String name) async {
    await tapWidget(
      tester,
      find.descendant(
        of: findCard(name),
        matching: find.byTooltip('Delete ingredient'),
      ),
    );
  }

  Future<void> confirmDeletion(WidgetTester tester) async {
    await tapWidget(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
  }

  group('Initial screen and empty state', () {
    testWidgets('WT27.1 - Displays screen heading', (tester) async {
      await pumpScreen(tester);

      expect(find.text('My Ingredients'), findsOneWidget);
    });

    testWidgets('WT27.2 - Displays screen description', (tester) async {
      await pumpScreen(tester);

      expect(
        find.text('Manage the ingredients available in your kitchen.'),
        findsOneWidget,
      );
    });

    testWidgets('WT27.3 - Displays add ingredient button', (tester) async {
      await pumpScreen(tester);

      expect(
        find.widgetWithText(ElevatedButton, 'Add Ingredient'),
        findsOneWidget,
      );
    });

    testWidgets('WT27.4 - Displays empty ingredient state', (tester) async {
      await pumpScreen(tester);

      expect(find.text('No Ingredients Yet'), findsOneWidget);

      expect(find.byType(IngredientCard), findsNothing);
    });

    testWidgets('WT27.5 - Displays first ingredient action', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Add Your First Ingredient'), findsOneWidget);
    });

    testWidgets('WT27.6 - Hides search when collection is empty', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(findSearchField(), findsNothing);
    });

    testWidgets('WT27.7 - Displays recommendation section', (tester) async {
      await pumpScreen(tester);

      expect(find.text('What Can You Cook?'), findsOneWidget);

      expect(findRecommendationButton(), findsOneWidget);
    });

    testWidgets('WT27.8 - Disables recommendations when empty', (tester) async {
      await pumpScreen(tester);

      final button = tester.widget<ElevatedButton>(findRecommendationButton());

      expect(button.onPressed, isNull);
    });
  });

  group('Ingredient collection display', () {
    testWidgets('WT27.9 - Displays all existing ingredients', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);

      expect(find.byType(IngredientCard), findsNWidgets(3));

      expect(findCard('Carrot'), findsOneWidget);
      expect(findCard('Milk'), findsOneWidget);
      expect(findCard('Red Onion'), findsOneWidget);
    });

    testWidgets('WT27.10 - Displays total ingredient count', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);

      expect(find.text('3 ingredients available'), findsOneWidget);
    });

    testWidgets('WT27.11 - Displays singular ingredient count', (tester) async {
      controller.addIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 200,
        unit: 'g',
      );

      await pumpScreen(tester);

      expect(find.text('1 ingredient available'), findsOneWidget);
    });

    testWidgets('WT27.12 - Displays search field with ingredients', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);

      expect(findSearchField(), findsOneWidget);
    });

    testWidgets('WT27.13 - Hides empty state with ingredients', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);

      expect(find.text('No Ingredients Yet'), findsNothing);
    });

    testWidgets('WT27.14 - Enables recommendations with ingredients', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);

      final button = tester.widget<ElevatedButton>(findRecommendationButton());

      expect(button.onPressed, isNotNull);
    });
  });

  group('Add ingredient integration', () {
    testWidgets('WT27.15 - Opens add ingredient dialog', (tester) async {
      await pumpScreen(tester);
      await openAddDialog(tester);

      expect(find.byType(AddEditIngredientDialog), findsOneWidget);
    });

    testWidgets('WT27.16 - Opens dialog from empty state action', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tapWidget(tester, find.text('Add Your First Ingredient'));

      expect(find.byType(AddEditIngredientDialog), findsOneWidget);
    });

    testWidgets('WT27.17 - Adds first ingredient successfully', (tester) async {
      await pumpScreen(tester);
      await openAddDialog(tester);

      await fillIngredientForm(tester, name: 'Carrot', quantity: '200');

      await submitIngredient(tester, 'Add Ingredient');

      expect(controller.ingredientCount, 1);
      expect(controller.ingredients.first.name, 'Carrot');
      expect(controller.ingredients.first.quantity, 200.0);
      expect(findCard('Carrot'), findsOneWidget);
      expect(find.text('1 ingredient available'), findsOneWidget);
    });

    testWidgets('WT27.18 - Adds ingredient to existing collection', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openAddDialog(tester);

      await fillIngredientForm(tester, name: 'Potato', quantity: '300');

      await submitIngredient(tester, 'Add Ingredient');

      expect(controller.ingredientCount, 4);
      expect(findCard('Potato'), findsOneWidget);
      expect(find.text('4 ingredients available'), findsOneWidget);
    });

    testWidgets('WT27.19 - Rejects duplicate ingredient submission', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openAddDialog(tester);

      await fillIngredientForm(tester, name: 'CARROT', quantity: '300');

      await submitIngredient(tester, 'Add Ingredient');

      expect(controller.ingredientCount, 3);
      expect(find.text('This ingredient already exists.'), findsOneWidget);

      expect(find.byType(AddEditIngredientDialog), findsOneWidget);
    });

    testWidgets('WT27.20 - Cancel does not add ingredient', (tester) async {
      await pumpScreen(tester);
      await openAddDialog(tester);

      await fillIngredientForm(tester, name: 'Carrot', quantity: '200');

      await tapWidget(tester, find.widgetWithText(TextButton, 'Cancel'));

      expect(controller.ingredients, isEmpty);

      expect(find.byType(AddEditIngredientDialog), findsNothing);
    });

    testWidgets('WT27.21 - Prevents outside dismissal of add dialog', (
      tester,
    ) async {
      await pumpScreen(tester);
      await openAddDialog(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditIngredientDialog), findsOneWidget);
    });
  });

  group('Edit ingredient integration', () {
    testWidgets('WT27.22 - Opens edit ingredient dialog', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openEditDialog(tester, 'Carrot');

      expect(find.text('Edit Ingredient'), findsOneWidget);
    });

    testWidgets('WT27.23 - Updates existing ingredient', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openEditDialog(tester, 'Carrot');

      await fillIngredientForm(tester, name: 'Fresh Carrot', quantity: '350');

      await submitIngredient(tester, 'Update Ingredient');

      expect(controller.ingredientCount, 3);
      expect(findCard('Carrot'), findsNothing);
      expect(findCard('Fresh Carrot'), findsOneWidget);

      final updated = controller.getIngredientById('ingredient_001');

      expect(updated!.quantity, 350.0);
      expect(updated.normalizedName, 'fresh carrot');
      expect(updated.version, 2);
    });

    testWidgets('WT27.24 - Allows quantity update with same name', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openEditDialog(tester, 'Carrot');

      await fillIngredientForm(tester, name: 'Carrot', quantity: '400');

      await submitIngredient(tester, 'Update Ingredient');

      expect(controller.getIngredientById('ingredient_001')!.quantity, 400.0);

      expect(controller.ingredientCount, 3);
    });

    testWidgets('WT27.25 - Rejects duplicate name during editing', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openEditDialog(tester, 'Carrot');

      await fillIngredientForm(tester, name: 'Milk', quantity: '200');

      await submitIngredient(tester, 'Update Ingredient');

      expect(find.text('This ingredient already exists.'), findsOneWidget);

      expect(controller.getIngredientById('ingredient_001')!.name, 'Carrot');
    });

    testWidgets('WT27.26 - Cancel preserves original ingredient', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openEditDialog(tester, 'Carrot');

      await fillIngredientForm(tester, name: 'Fresh Carrot', quantity: '350');

      await tapWidget(tester, find.widgetWithText(TextButton, 'Cancel'));

      expect(findCard('Carrot'), findsOneWidget);
      expect(findCard('Fresh Carrot'), findsNothing);

      expect(controller.getIngredientById('ingredient_001')!.quantity, 200.0);
    });
  });

  group('Delete ingredient integration', () {
    testWidgets('WT27.27 - Opens delete confirmation dialog', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openDeleteDialog(tester, 'Carrot');

      expect(find.text('Delete Ingredient'), findsOneWidget);

      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('WT27.28 - Displays ingredient name in confirmation', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openDeleteDialog(tester, 'Carrot');

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Carrot'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('WT27.29 - Cancel preserves ingredient', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openDeleteDialog(tester, 'Carrot');

      await tapWidget(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Cancel'),
        ),
      );

      expect(controller.ingredientCount, 3);
      expect(findCard('Carrot'), findsOneWidget);
    });

    testWidgets('WT27.30 - Deletes selected ingredient', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openDeleteDialog(tester, 'Carrot');
      await confirmDeletion(tester);

      expect(controller.ingredientCount, 2);
      expect(findCard('Carrot'), findsNothing);
      expect(findCard('Milk'), findsOneWidget);
      expect(findCard('Red Onion'), findsOneWidget);

      expect(find.text('2 ingredients available'), findsOneWidget);
    });

    testWidgets('WT27.31 - Prevents outside dismissal of confirmation', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await openDeleteDialog(tester, 'Carrot');

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      expect(controller.ingredientCount, 3);
    });

    testWidgets('WT27.32 - Restores empty state after final deletion', (
      tester,
    ) async {
      controller.addIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 200,
        unit: 'g',
      );

      await pumpScreen(tester);
      await openDeleteDialog(tester, 'Carrot');
      await confirmDeletion(tester);

      expect(controller.ingredients, isEmpty);
      expect(find.text('No Ingredients Yet'), findsOneWidget);

      expect(findSearchField(), findsNothing);

      final button = tester.widget<ElevatedButton>(findRecommendationButton());

      expect(button.onPressed, isNull);
    });
  });

  group('Search functionality', () {
    testWidgets('WT27.33 - Searches by ingredient name', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Carrot');

      expect(findCard('Carrot'), findsOneWidget);
      expect(findCard('Milk'), findsNothing);
      expect(findCard('Red Onion'), findsNothing);
    });

    testWidgets('WT27.34 - Supports partial search', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Onion');

      expect(findCard('Red Onion'), findsOneWidget);
      expect(controller.resultCount, 1);
    });

    testWidgets('WT27.35 - Supports case-insensitive search', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'MILK');

      expect(findCard('Milk'), findsOneWidget);
      expect(controller.resultCount, 1);
    });

    testWidgets('WT27.36 - Normalizes search whitespace', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, '  Red   Onion  ');

      expect(findCard('Red Onion'), findsOneWidget);
      expect(controller.resultCount, 1);
    });

    testWidgets('WT27.37 - Displays search result and total counts', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Milk');

      expect(find.text('1 ingredient found'), findsOneWidget);

      expect(find.text('3 ingredients available'), findsOneWidget);
    });

    testWidgets('WT27.38 - Displays no search results state', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Banana');

      expect(find.text('No Ingredients Found'), findsOneWidget);

      expect(find.text('0 ingredients found'), findsOneWidget);

      expect(find.byType(IngredientCard), findsNothing);
    });

    testWidgets('WT27.39 - Clears search using clear icon', (tester) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Milk');

      await tapWidget(tester, find.byTooltip('Clear search'));

      expect(controller.searchQuery, isEmpty);
      expect(find.byType(IngredientCard), findsNWidgets(3));
    });

    testWidgets('WT27.40 - Clears search using empty state action', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Banana');

      await tapWidget(tester, find.text('Clear search'));

      expect(controller.searchQuery, isEmpty);
      expect(controller.resultCount, 3);
    });

    testWidgets('WT27.41 - Restores existing controller search query', (
      tester,
    ) async {
      addSampleIngredients();

      controller.updateSearchQuery('Milk');

      await pumpScreen(tester);

      final field = tester.widget<TextField>(findSearchField());

      expect(field.controller!.text, 'Milk');
      expect(findCard('Milk'), findsOneWidget);
      expect(controller.resultCount, 1);
    });

    testWidgets('WT27.42 - Clears search after successful addition', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Milk');
      await openAddDialog(tester);

      await fillIngredientForm(tester, name: 'Potato', quantity: '300');

      await submitIngredient(tester, 'Add Ingredient');

      expect(controller.searchQuery, isEmpty);
      expect(controller.ingredientCount, 4);
      expect(findCard('Potato'), findsOneWidget);
    });

    testWidgets('WT27.43 - Clears search after successful update', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Carrot');
      await openEditDialog(tester, 'Carrot');

      await fillIngredientForm(tester, name: 'Fresh Carrot', quantity: '350');

      await submitIngredient(tester, 'Update Ingredient');

      expect(controller.searchQuery, isEmpty);
      expect(controller.resultCount, 3);
      expect(findCard('Fresh Carrot'), findsOneWidget);
    });

    testWidgets('WT27.44 - Updates search results after deletion', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);
      await search(tester, 'Carrot');
      await openDeleteDialog(tester, 'Carrot');
      await confirmDeletion(tester);

      expect(controller.ingredientCount, 2);
      expect(controller.searchQuery, 'Carrot');
      expect(controller.resultCount, 0);

      expect(find.text('No Ingredients Found'), findsOneWidget);
    });
  });

  group('Recommendation integration', () {
    testWidgets('WT27.45 - Executes recommendation callback', (tester) async {
      addSampleIngredients();

      var callbackCount = 0;

      await pumpScreen(
        tester,
        onFindRecipes: () {
          callbackCount++;
        },
      );

      await tapWidget(tester, findRecommendationButton());

      expect(callbackCount, 1);
    });

    testWidgets('WT27.46 - Displays temporary recommendation feedback', (
      tester,
    ) async {
      addSampleIngredients();

      await pumpScreen(tester);

      await tapWidget(tester, findRecommendationButton());

      expect(
        find.text('Recipe recommendations will be available soon.'),
        findsOneWidget,
      );
    });

    testWidgets('WT27.47 - Recommendation uses full ingredient collection', (
      tester,
    ) async {
      addSampleIngredients();

      Set<String>? availableNames;

      await pumpScreen(
        tester,
        onFindRecipes: () {
          availableNames = controller.availableIngredientNames;
        },
      );

      await search(tester, 'Milk');

      await tapWidget(tester, findRecommendationButton());

      expect(availableNames, equals({'carrot', 'milk', 'red onion'}));
    });
  });

  group('Responsive layout and state updates', () {
    testWidgets('WT27.48 - Supports narrow mobile screen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      addSampleIngredients();

      await pumpScreen(tester);

      expect(tester.takeException(), isNull);
      expect(findCard('Carrot'), findsOneWidget);
    });

    testWidgets('WT27.49 - Supports landscape screen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(640, 320));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      addSampleIngredients();

      await pumpScreen(tester);

      await tester.ensureVisible(findRecommendationButton());

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT27.50 - Supports increased text scaling', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      addSampleIngredients();

      await pumpScreen(tester, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT27.51 - Updates screen when controller changes', (
      tester,
    ) async {
      await pumpScreen(tester);

      controller.addIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 200,
        unit: 'g',
      );

      await tester.pumpAndSettle();

      expect(findCard('Carrot'), findsOneWidget);
      expect(find.text('No Ingredients Yet'), findsNothing);
    });

    testWidgets('WT27.52 - Preserves ingredient identity after update', (
      tester,
    ) async {
      addSampleIngredients();

      final IngredientModel original = controller.ingredients.first;

      await pumpScreen(tester);

      await openEditDialog(tester, 'Carrot');

      await fillIngredientForm(tester, name: 'Fresh Carrot', quantity: '350');

      await submitIngredient(tester, 'Update Ingredient');

      final updated = controller.getIngredientById(original.id);

      expect(updated, isNotNull);
      expect(updated!.id, original.id);
      expect(updated.createdAt, original.createdAt);
      expect(updated.version, original.version + 1);
    });
  });
}
