import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/recipe_form_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/widgets/recipe/instruction_input_card.dart';
import 'package:smart_cook/widgets/recipe/recipe_instructions_form_section.dart';

Future<void> pumpInstructionSection(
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
                        child: const RecipeInstructionsFormSection(),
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

Finder instructionField(int cardIndex) {
  return find.descendant(
    of: find.byType(InstructionInputCard).at(cardIndex),
    matching: find.byType(TextFormField),
  );
}

Finder removeButton(int cardIndex) {
  return find.descendant(
    of: find.byType(InstructionInputCard).at(cardIndex),
    matching: find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Remove step',
    ),
  );
}

Future<void> addStep(WidgetTester tester) async {
  final button = find.text('Add Step');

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
    testWidgets('Instruction section displays required headings', (
      tester,
    ) async {
      await pumpInstructionSection(tester, controller);

      expect(find.text('Cooking Instructions'), findsOneWidget);
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Add Step'), findsOneWidget);

      expect(
        find.text('Add the cooking instructions in the correct order.'),
        findsOneWidget,
      );
    });

    testWidgets('Initial instruction field supports multiline input', (
      tester,
    ) async {
      await pumpInstructionSection(tester, controller);

      expect(find.byType(InstructionInputCard), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Cooking Instruction'), findsOneWidget);

      final field = tester.widget<TextField>(
        find.descendant(
          of: instructionField(0),
          matching: find.byType(TextField),
        ),
      );

      expect(field.maxLines, 3);
      expect(field.keyboardType, TextInputType.multiline);
    });

    testWidgets('Existing instruction text is displayed correctly', (
      tester,
    ) async {
      controller.updateInstruction(
        controller.instructions.first.id,
        'Mix the ingredients.',
      );

      await pumpInstructionSection(tester, controller);

      final field = tester.widget<TextFormField>(instructionField(0));

      expect(field.controller!.text, 'Mix the ingredients.');
    });
  });

  group('Instruction Input Handling', () {
    testWidgets('Entering instruction text updates controller', (tester) async {
      await pumpInstructionSection(tester, controller);

      await tester.enterText(instructionField(0), 'Heat the frying pan.');

      await tester.pumpAndSettle();

      expect(controller.instructions.first.instruction, 'Heat the frying pan.');

      expect(controller.hasUnsavedChanges, isTrue);
    });

    testWidgets('Multiline instruction text is preserved', (tester) async {
      await pumpInstructionSection(tester, controller);

      const instruction = 'Add the ingredients.\nMix everything well.';

      await tester.enterText(instructionField(0), instruction);

      await tester.pumpAndSettle();

      expect(controller.instructions.first.instruction, instruction);

      final field = tester.widget<TextFormField>(instructionField(0));

      expect(field.controller!.text, instruction);
    });
  });

  group('Dynamic Instruction Management', () {
    testWidgets('Add Step creates a new instruction card', (tester) async {
      await pumpInstructionSection(tester, controller);

      await addStep(tester);

      expect(controller.instructions.length, 2);
      expect(find.byType(InstructionInputCard), findsNWidgets(2));
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 2'), findsOneWidget);
    });

    testWidgets('Last instruction remove button is disabled', (tester) async {
      await pumpInstructionSection(tester, controller);

      final button = tester.widget<IconButton>(removeButton(0));

      expect(button.onPressed, isNull);
      expect(controller.instructions.length, 1);
    });

    testWidgets('Remove buttons are enabled for multiple steps', (
      tester,
    ) async {
      await pumpInstructionSection(tester, controller);

      await addStep(tester);

      final firstButton = tester.widget<IconButton>(removeButton(0));

      final secondButton = tester.widget<IconButton>(removeButton(1));

      expect(firstButton.onPressed, isNotNull);
      expect(secondButton.onPressed, isNotNull);
    });

    testWidgets('Adding a step preserves existing instruction text', (
      tester,
    ) async {
      await pumpInstructionSection(tester, controller);

      await tester.enterText(instructionField(0), 'Prepare the ingredients.');

      await tester.pumpAndSettle();
      await addStep(tester);

      expect(controller.instructions.length, 2);

      expect(
        controller.instructions.first.instruction,
        'Prepare the ingredients.',
      );

      final firstField = tester.widget<TextFormField>(instructionField(0));

      final secondField = tester.widget<TextFormField>(instructionField(1));

      expect(firstField.controller!.text, 'Prepare the ingredients.');

      expect(secondField.controller!.text, isEmpty);
    });

    testWidgets('Removing a step preserves remaining instruction text', (
      tester,
    ) async {
      controller.updateInstruction(
        controller.instructions.first.id,
        'Prepare the ingredients.',
      );

      controller.addInstruction();

      final secondId = controller.instructions.last.id;

      controller.updateInstruction(secondId, 'Cook over medium heat.');

      await pumpInstructionSection(tester, controller);

      await tester.ensureVisible(removeButton(0));
      await tester.tap(removeButton(0));
      await tester.pumpAndSettle();

      expect(controller.instructions.length, 1);
      expect(controller.instructions.first.id, secondId);

      expect(
        controller.instructions.first.instruction,
        'Cook over medium heat.',
      );

      final field = tester.widget<TextFormField>(instructionField(0));

      expect(field.controller!.text, 'Cook over medium heat.');

      final button = tester.widget<IconButton>(removeButton(0));

      expect(button.onPressed, isNull);
    });

    testWidgets('Step numbers update after removing a middle step', (
      tester,
    ) async {
      controller.updateInstruction(
        controller.instructions.first.id,
        'Prepare the ingredients.',
      );

      controller.addInstruction();

      controller.updateInstruction(
        controller.instructions.last.id,
        'Mix the ingredients.',
      );

      controller.addInstruction();

      final thirdId = controller.instructions.last.id;

      controller.updateInstruction(thirdId, 'Serve the meal.');

      await pumpInstructionSection(tester, controller);

      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 2'), findsOneWidget);
      expect(find.text('Step 3'), findsOneWidget);

      await tester.ensureVisible(removeButton(1));
      await tester.tap(removeButton(1));
      await tester.pumpAndSettle();

      expect(controller.instructions.length, 2);
      expect(controller.instructions.last.id, thirdId);

      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 2'), findsOneWidget);
      expect(find.text('Step 3'), findsNothing);

      final firstField = tester.widget<TextFormField>(instructionField(0));

      final secondField = tester.widget<TextFormField>(instructionField(1));

      expect(firstField.controller!.text, 'Prepare the ingredients.');

      expect(secondField.controller!.text, 'Serve the meal.');
    });
  });

  group('Form Validation', () {
    testWidgets('Empty instruction displays validation error', (tester) async {
      final formKey = GlobalKey<FormState>();

      await pumpInstructionSection(tester, controller, formKey: formKey);

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(find.text('Please enter a cooking instruction.'), findsOneWidget);
    });

    testWidgets('Whitespace-only instruction is rejected', (tester) async {
      final formKey = GlobalKey<FormState>();

      controller.updateInstruction(controller.instructions.first.id, '   ');

      await pumpInstructionSection(tester, controller, formKey: formKey);

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(find.text('Please enter a cooking instruction.'), findsOneWidget);
    });

    testWidgets('Valid instructions pass form validation', (tester) async {
      final formKey = GlobalKey<FormState>();

      controller.updateInstruction(
        controller.instructions.first.id,
        'Mix the ingredients.',
      );

      controller.addInstruction();

      controller.updateInstruction(
        controller.instructions.last.id,
        'Cook until golden brown.',
      );

      await pumpInstructionSection(tester, controller, formKey: formKey);

      expect(formKey.currentState!.validate(), isTrue);

      await tester.pumpAndSettle();

      expect(find.text('Please enter a cooking instruction.'), findsNothing);
    });
  });

  group('Responsive Layout', () {
    testWidgets('Instruction card supports narrow screen layouts', (
      tester,
    ) async {
      await pumpInstructionSection(tester, controller, width: 320);

      expect(find.text('Step 1'), findsOneWidget);
      expect(instructionField(0), findsOneWidget);
      expect(find.text('Add Step'), findsOneWidget);

      expect(tester.getSize(instructionField(0)).width, lessThanOrEqualTo(320));

      expect(tester.takeException(), isNull);
    });

    testWidgets('Instruction card supports larger text sizes', (tester) async {
      await pumpInstructionSection(
        tester,
        controller,
        width: 360,
        textScale: 1.5,
      );

      expect(find.text('Step 1'), findsOneWidget);
      expect(instructionField(0), findsOneWidget);
      expect(find.text('Add Step'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
