import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/ingredient_form_data.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/widgets/ingredient/add_edit_ingredient_dialog.dart';

void main() {
  late IngredientsController controller;
  IngredientFormData? result;

  setUp(() {
    controller = IngredientsController();
    result = null;
  });

  tearDown(() {
    controller.dispose();
  });

  IngredientModel createIngredient() {
    return const IngredientModel(
      id: 'ingredient_001',
      name: 'Carrot',
      normalizedName: 'carrot',
      quantity: 200,
      unit: 'g',
    );
  }

  void addExistingIngredient() {
    controller.addIngredient(
      id: 'ingredient_001',
      name: 'Carrot',
      quantity: 200,
      unit: 'g',
    );
  }

  Finder findField(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
  }

  Future<void> openDialog(
    WidgetTester tester, {
    IngredientModel? ingredient,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showDialog<IngredientFormData>(
                      context: context,
                      barrierDismissible: false,
                      builder: (dialogContext) {
                        return MediaQuery(
                          data: MediaQuery.of(
                            dialogContext,
                          ).copyWith(textScaler: TextScaler.linear(textScale)),
                          child: AddEditIngredientDialog(
                            controller: controller,
                            ingredient: ingredient,
                          ),
                        );
                      },
                    );
                  },
                  child: const Text('Open Dialog'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();
  }

  Future<void> enterField(
    WidgetTester tester,
    String label,
    String value,
  ) async {
    final field = findField(label);

    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String name = 'Carrot',
    String quantity = '200',
  }) async {
    await enterField(tester, 'Ingredient Name', name);

    await enterField(tester, 'Quantity', quantity);
  }

  Future<void> pressButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(ElevatedButton, label);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('Add ingredient dialog display', () {
    testWidgets('WT26.1 - Displays add ingredient dialog', (tester) async {
      await openDialog(tester);

      expect(find.byType(AddEditIngredientDialog), findsOneWidget);

      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('WT26.2 - Displays add ingredient title', (tester) async {
      await openDialog(tester);

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Add Ingredient'),
        ),
        findsWidgets,
      );
    });

    testWidgets('WT26.3 - Displays required input fields', (tester) async {
      await openDialog(tester);

      expect(findField('Ingredient Name'), findsOneWidget);

      expect(findField('Quantity'), findsOneWidget);

      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });

    testWidgets('WT26.4 - Starts with empty ingredient name', (tester) async {
      await openDialog(tester);

      final field = tester.widget<TextField>(findField('Ingredient Name'));

      expect(field.controller!.text, isEmpty);
    });

    testWidgets('WT26.5 - Starts with empty quantity', (tester) async {
      await openDialog(tester);

      final field = tester.widget<TextField>(findField('Quantity'));

      expect(field.controller!.text, isEmpty);
    });

    testWidgets('WT26.6 - Uses grams as default unit', (tester) async {
      await openDialog(tester);

      final dropdown = tester.state<FormFieldState<String>>(
        find.byType(DropdownButtonFormField<String>),
      );

      expect(dropdown.value, 'g');
    });

    testWidgets('WT26.7 - Displays add and cancel buttons', (tester) async {
      await openDialog(tester);

      expect(
        find.widgetWithText(ElevatedButton, 'Add Ingredient'),
        findsOneWidget,
      );

      expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
    });
  });

  group('Input validation', () {
    testWidgets('WT26.8 - Rejects empty form submission', (tester) async {
      await openDialog(tester);

      await pressButton(tester, 'Add Ingredient');

      expect(find.text('Please enter an ingredient name.'), findsOneWidget);

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );

      expect(result, isNull);
    });

    testWidgets('WT26.9 - Rejects whitespace-only ingredient name', (
      tester,
    ) async {
      await openDialog(tester);

      await fillForm(tester, name: '   ');

      await pressButton(tester, 'Add Ingredient');

      expect(find.text('Please enter an ingredient name.'), findsOneWidget);
    });

    testWidgets('WT26.10 - Rejects empty quantity', (tester) async {
      await openDialog(tester);

      await fillForm(tester, quantity: '');

      await pressButton(tester, 'Add Ingredient');

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );
    });

    testWidgets('WT26.11 - Rejects zero quantity', (tester) async {
      await openDialog(tester);

      await fillForm(tester, quantity: '0');

      await pressButton(tester, 'Add Ingredient');

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );
    });

    testWidgets('WT26.12 - Rejects negative quantity', (tester) async {
      await openDialog(tester);

      await fillForm(tester, quantity: '-10');

      await pressButton(tester, 'Add Ingredient');

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );
    });

    testWidgets('WT26.13 - Rejects non-numeric quantity', (tester) async {
      await openDialog(tester);

      await fillForm(tester, quantity: 'abc');

      await pressButton(tester, 'Add Ingredient');

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );
    });

    testWidgets('WT26.14 - Rejects duplicate ingredient name', (tester) async {
      addExistingIngredient();

      await openDialog(tester);
      await fillForm(tester);

      await pressButton(tester, 'Add Ingredient');

      expect(find.text('This ingredient already exists.'), findsOneWidget);

      expect(result, isNull);
    });

    testWidgets('WT26.15 - Rejects normalized duplicate name', (tester) async {
      addExistingIngredient();

      await openDialog(tester);

      await fillForm(tester, name: '  CARROT  ');

      await pressButton(tester, 'Add Ingredient');

      expect(find.text('This ingredient already exists.'), findsOneWidget);
    });

    testWidgets('WT26.16 - Rejects excessively long ingredient name', (
      tester,
    ) async {
      await openDialog(tester);

      await fillForm(tester, name: List.filled(101, 'a').join());

      await pressButton(tester, 'Add Ingredient');

      expect(
        find.text('Ingredient name cannot exceed 100 characters.'),
        findsOneWidget,
      );
    });
  });

  group('Add ingredient submission', () {
    testWidgets('WT26.17 - Returns valid ingredient form data', (tester) async {
      await openDialog(tester);
      await fillForm(tester);

      await pressButton(tester, 'Add Ingredient');

      expect(result, isNotNull);
      expect(result!.name, 'Carrot');
      expect(result!.quantity, 200.0);
      expect(result!.unit, 'g');

      expect(find.byType(AddEditIngredientDialog), findsNothing);
    });

    testWidgets('WT26.18 - Accepts decimal quantity', (tester) async {
      await openDialog(tester);

      await fillForm(tester, name: 'Rice', quantity: '1.5');

      await pressButton(tester, 'Add Ingredient');

      expect(result, isNotNull);
      expect(result!.quantity, 1.5);
    });

    testWidgets('WT26.19 - Normalizes ingredient name spacing', (tester) async {
      await openDialog(tester);

      await fillForm(tester, name: '  Red   Onion  ');

      await pressButton(tester, 'Add Ingredient');

      expect(result, isNotNull);
      expect(result!.name, 'Red Onion');
    });

    testWidgets('WT26.20 - Returns selected measurement unit', (tester) async {
      await openDialog(tester);

      await fillForm(tester, name: 'Milk', quantity: '500');

      final dropdown = find.byType(DropdownButtonFormField<String>);

      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('ml').last);
      await tester.pumpAndSettle();

      await pressButton(tester, 'Add Ingredient');

      expect(result, isNotNull);
      expect(result!.unit, 'ml');
    });

    testWidgets('WT26.21 - Does not directly modify controller data', (
      tester,
    ) async {
      await openDialog(tester);
      await fillForm(tester);

      await pressButton(tester, 'Add Ingredient');

      expect(result, isNotNull);
      expect(controller.ingredients, isEmpty);
    });

    testWidgets('WT26.22 - Cancels without returning form data', (
      tester,
    ) async {
      await openDialog(tester);
      await fillForm(tester);

      final cancel = find.widgetWithText(TextButton, 'Cancel');

      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(controller.ingredients, isEmpty);

      expect(find.byType(AddEditIngredientDialog), findsNothing);
    });
  });

  group('Edit ingredient dialog', () {
    testWidgets('WT26.23 - Displays edit ingredient title', (tester) async {
      await openDialog(tester, ingredient: createIngredient());

      expect(find.text('Edit Ingredient'), findsOneWidget);
    });

    testWidgets('WT26.24 - Prefills existing ingredient name', (tester) async {
      await openDialog(tester, ingredient: createIngredient());

      final field = tester.widget<TextField>(findField('Ingredient Name'));

      expect(field.controller!.text, 'Carrot');
    });

    testWidgets('WT26.25 - Prefills existing ingredient quantity', (
      tester,
    ) async {
      await openDialog(tester, ingredient: createIngredient());

      final field = tester.widget<TextField>(findField('Quantity'));

      expect(double.parse(field.controller!.text), 200.0);
    });

    testWidgets('WT26.26 - Prefills existing measurement unit', (tester) async {
      await openDialog(
        tester,
        ingredient: createIngredient().copyWith(unit: 'kg'),
      );

      final dropdown = tester.state<FormFieldState<String>>(
        find.byType(DropdownButtonFormField<String>),
      );

      expect(dropdown.value, 'kg');
    });

    testWidgets('WT26.27 - Displays update ingredient button', (tester) async {
      await openDialog(tester, ingredient: createIngredient());

      expect(
        find.widgetWithText(ElevatedButton, 'Update Ingredient'),
        findsOneWidget,
      );
    });

    testWidgets('WT26.28 - Allows existing name during editing', (
      tester,
    ) async {
      addExistingIngredient();

      await openDialog(tester, ingredient: controller.ingredients.first);

      await enterField(tester, 'Quantity', '350');

      await pressButton(tester, 'Update Ingredient');

      expect(result, isNotNull);
      expect(result!.name, 'Carrot');
      expect(result!.quantity, 350.0);
    });

    testWidgets('WT26.29 - Rejects another existing ingredient name', (
      tester,
    ) async {
      addExistingIngredient();

      controller.addIngredient(
        id: 'ingredient_002',
        name: 'Milk',
        quantity: 500,
        unit: 'ml',
      );

      await openDialog(tester, ingredient: controller.ingredients.first);

      await enterField(tester, 'Ingredient Name', 'MILK');

      await pressButton(tester, 'Update Ingredient');

      expect(find.text('This ingredient already exists.'), findsOneWidget);

      expect(result, isNull);
    });

    testWidgets('WT26.30 - Returns updated ingredient form data', (
      tester,
    ) async {
      await openDialog(tester, ingredient: createIngredient());

      await fillForm(tester, name: 'Fresh Carrot', quantity: '350');

      await pressButton(tester, 'Update Ingredient');

      expect(result, isNotNull);
      expect(result!.name, 'Fresh Carrot');
      expect(result!.quantity, 350.0);
      expect(result!.unit, 'g');
    });

    testWidgets('WT26.31 - Cancel preserves original ingredient', (
      tester,
    ) async {
      addExistingIngredient();

      await openDialog(tester, ingredient: controller.ingredients.first);

      await fillForm(tester, name: 'Fresh Carrot', quantity: '350');

      final cancel = find.widgetWithText(TextButton, 'Cancel');

      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(controller.ingredients.first.name, 'Carrot');
      expect(controller.ingredients.first.quantity, 200.0);
    });
  });

  group('Dialog behaviour and responsive layout', () {
    testWidgets('WT26.32 - Prevents outside tap dismissal', (tester) async {
      await openDialog(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditIngredientDialog), findsOneWidget);
    });

    testWidgets('WT26.33 - Supports narrow mobile screen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await openDialog(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(AddEditIngredientDialog), findsOneWidget);
    });

    testWidgets('WT26.34 - Supports increased text scaling', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await openDialog(tester, textScale: 1.5);

      expect(tester.takeException(), isNull);

      final cancel = find.widgetWithText(TextButton, 'Cancel');

      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();

      expect(find.byType(AddEditIngredientDialog), findsNothing);
    });
  });
}
