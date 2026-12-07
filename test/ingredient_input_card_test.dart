import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/recipe_form_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/widgets/recipe/ingredient_input_card.dart';
import 'package:smart_cook/widgets/recipe/recipe_ingredients_form_section.dart';

Future<void> pumpIngredientSection(
  WidgetTester tester,
  RecipeFormController controller, {
  GlobalKey<FormState>? formKey,
  double width = 600,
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
                child: SingleChildScrollView(
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: Form(
                        key: formKey,
                        child: const RecipeIngredientsFormSection(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

Finder ingredientField(int cardIndex, int fieldIndex) {
  return find
      .descendant(
        of: find.byType(IngredientInputCard).at(cardIndex),
        matching: find.byType(TextFormField),
      )
      .at(fieldIndex);
}

Finder removeButton(int cardIndex) {
  return find.descendant(
    of: find.byType(IngredientInputCard).at(cardIndex),
    matching: find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Remove ingredient',
    ),
  );
}

Future<void> addIngredient(WidgetTester tester) async {
  final button = find.text('Add Ingredient');

  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  late RecipeFormController controller;

  setUp(() {
    controller = RecipeFormController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('Initial UI Rendering', () {
    testWidgets('Ingredient section displays required headings', (
      tester,
    ) async {
      await pumpIngredientSection(tester, controller);

      expect(find.text('Ingredients'), findsOneWidget);
      expect(find.text('Ingredient 1'), findsOneWidget);
      expect(find.text('Add Ingredient'), findsOneWidget);
      expect(
        find.text('Add the ingredients and quantities needed for your recipe.'),
        findsOneWidget,
      );
    });

    testWidgets('Initial ingredient input fields are displayed', (
      tester,
    ) async {
      await pumpIngredientSection(tester, controller);

      expect(find.byType(IngredientInputCard), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Ingredient Name'), findsOneWidget);
      expect(find.text('Quantity'), findsOneWidget);
      expect(find.text('Unit'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });

    testWidgets('Existing ingredient values are displayed correctly', (
      tester,
    ) async {
      controller.updateIngredient(
        controller.ingredients.first.id,
        name: 'Flour',
        quantity: '200',
        unit: 'g',
      );

      await pumpIngredientSection(tester, controller);

      final nameField = tester.widget<TextFormField>(ingredientField(0, 0));

      final quantityField = tester.widget<TextFormField>(ingredientField(0, 1));

      expect(nameField.controller!.text, 'Flour');
      expect(quantityField.controller!.text, '200');

      final dropdown = tester.state<FormFieldState<String>>(
        find.byType(DropdownButtonFormField<String>),
      );

      expect(dropdown.value, 'g');
    });
  });

  group('Ingredient Input Handling', () {
    testWidgets('Entering ingredient name updates controller', (tester) async {
      await pumpIngredientSection(tester, controller);

      await tester.enterText(ingredientField(0, 0), 'Tomato');

      await tester.pumpAndSettle();

      expect(controller.ingredients.first.name, 'Tomato');
      expect(controller.hasUnsavedChanges, isTrue);
    });

    testWidgets('Entering decimal quantity updates controller', (tester) async {
      await pumpIngredientSection(tester, controller);

      await tester.enterText(ingredientField(0, 1), '1.5');

      await tester.pumpAndSettle();

      expect(controller.ingredients.first.quantity, '1.5');
    });

    testWidgets('Selecting a unit updates controller', (tester) async {
      await pumpIngredientSection(tester, controller);

      final dropdown = find.byType(DropdownButtonFormField<String>);

      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('cup').last);
      await tester.pumpAndSettle();

      expect(controller.ingredients.first.unit, 'cup');
    });
  });

  group('Dynamic Ingredient Management', () {
    testWidgets('Add Ingredient creates a new ingredient card', (tester) async {
      await pumpIngredientSection(tester, controller);

      await addIngredient(tester);

      expect(controller.ingredients.length, 2);
      expect(find.byType(IngredientInputCard), findsNWidgets(2));
      expect(find.text('Ingredient 1'), findsOneWidget);
      expect(find.text('Ingredient 2'), findsOneWidget);
    });

    testWidgets('Last ingredient remove button is disabled', (tester) async {
      await pumpIngredientSection(tester, controller);

      final button = tester.widget<IconButton>(removeButton(0));

      expect(button.onPressed, isNull);
      expect(controller.ingredients.length, 1);
    });

    testWidgets('Remove buttons are enabled for multiple ingredients', (
      tester,
    ) async {
      await pumpIngredientSection(tester, controller);

      await addIngredient(tester);

      final firstButton = tester.widget<IconButton>(removeButton(0));

      final secondButton = tester.widget<IconButton>(removeButton(1));

      expect(firstButton.onPressed, isNotNull);
      expect(secondButton.onPressed, isNotNull);
    });

    testWidgets('Adding an ingredient preserves existing input values', (
      tester,
    ) async {
      await pumpIngredientSection(tester, controller);

      await tester.enterText(ingredientField(0, 0), 'Flour');

      await tester.enterText(ingredientField(0, 1), '200');

      await tester.pumpAndSettle();
      await addIngredient(tester);

      expect(controller.ingredients.length, 2);
      expect(controller.ingredients.first.name, 'Flour');
      expect(controller.ingredients.first.quantity, '200');

      final nameField = tester.widget<TextFormField>(ingredientField(0, 0));

      final quantityField = tester.widget<TextFormField>(ingredientField(0, 1));

      expect(nameField.controller!.text, 'Flour');
      expect(quantityField.controller!.text, '200');
    });

    testWidgets('Removing an ingredient preserves remaining values', (
      tester,
    ) async {
      controller.updateIngredient(
        controller.ingredients.first.id,
        name: 'Flour',
        quantity: '200',
      );

      controller.addIngredient();

      final secondId = controller.ingredients.last.id;

      controller.updateIngredient(
        secondId,
        name: 'Milk',
        quantity: '1',
        unit: 'cup',
      );

      await pumpIngredientSection(tester, controller);

      await tester.ensureVisible(removeButton(0));
      await tester.tap(removeButton(0));
      await tester.pumpAndSettle();

      expect(controller.ingredients.length, 1);
      expect(controller.ingredients.first.id, secondId);
      expect(controller.ingredients.first.name, 'Milk');
      expect(controller.ingredients.first.quantity, '1');
      expect(controller.ingredients.first.unit, 'cup');
      expect(find.text('Ingredient 1'), findsOneWidget);
      expect(find.text('Ingredient 2'), findsNothing);

      final nameField = tester.widget<TextFormField>(ingredientField(0, 0));

      final quantityField = tester.widget<TextFormField>(ingredientField(0, 1));

      expect(nameField.controller!.text, 'Milk');
      expect(quantityField.controller!.text, '1');

      final button = tester.widget<IconButton>(removeButton(0));

      expect(button.onPressed, isNull);
    });
  });

  group('Form Validation', () {
    testWidgets('Empty ingredient fields display validation errors', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();

      await pumpIngredientSection(tester, controller, formKey: formKey);

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(find.text('Please enter an ingredient name.'), findsOneWidget);

      expect(find.text('Please enter a quantity.'), findsOneWidget);
    });

    testWidgets('Zero quantity displays validation error', (tester) async {
      final formKey = GlobalKey<FormState>();

      controller.updateIngredient(
        controller.ingredients.first.id,
        name: 'Flour',
        quantity: '0',
        unit: 'g',
      );

      await pumpIngredientSection(tester, controller, formKey: formKey);

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );
    });

    testWidgets('Valid ingredient values pass form validation', (tester) async {
      final formKey = GlobalKey<FormState>();

      controller.updateIngredient(
        controller.ingredients.first.id,
        name: 'Flour',
        quantity: '200',
        unit: 'g',
      );

      await pumpIngredientSection(tester, controller, formKey: formKey);

      expect(formKey.currentState!.validate(), isTrue);

      await tester.pumpAndSettle();

      expect(find.text('Please enter an ingredient name.'), findsNothing);

      expect(find.text('Please enter a quantity.'), findsNothing);
    });
  });

  group('Responsive Layout', () {
    testWidgets('Ingredient card supports narrow screen layouts', (
      tester,
    ) async {
      await pumpIngredientSection(tester, controller, width: 320);

      final quantityPosition = tester.getTopLeft(ingredientField(0, 1));

      final unitPosition = tester.getTopLeft(
        find.byType(DropdownButtonFormField<String>),
      );

      expect(unitPosition.dy, greaterThan(quantityPosition.dy));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ingredient card supports larger text sizes', (tester) async {
      await pumpIngredientSection(
        tester,
        controller,
        width: 360,
        textScale: 1.5,
      );

      final quantityPosition = tester.getTopLeft(ingredientField(0, 1));

      final unitPosition = tester.getTopLeft(
        find.byType(DropdownButtonFormField<String>),
      );

      expect(unitPosition.dy, greaterThan(quantityPosition.dy));
      expect(find.text('Add Ingredient'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
