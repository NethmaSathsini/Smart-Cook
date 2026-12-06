import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/widgets/recipe/cooking_instructions_list.dart';

void main() {
  const sampleInstructions = [
    'Prepare the vegetables.',
    'Heat the oil in a pan.',
    'Add the vegetables and cook.',
    'Add the cooked rice.',
    'Add salt and mix well.',
    'Serve while warm.',
  ];

  Future<void> pumpInstructions(
    WidgetTester tester,
    List<String> instructions,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: CookingInstructionsList(instructions: instructions),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('Cooking Instructions List Widget Tests', () {
    testWidgets('WT18.1 - Displays section heading', (tester) async {
      await pumpInstructions(tester, sampleInstructions);

      expect(find.text('Cooking Instructions'), findsOneWidget);
    });

    testWidgets('WT18.2 - Displays a single instruction', (tester) async {
      await pumpInstructions(tester, ['Prepare the vegetables.']);

      expect(find.text('Prepare the vegetables.'), findsOneWidget);
    });

    testWidgets('WT18.3 - Displays all cooking instructions', (tester) async {
      await pumpInstructions(tester, sampleInstructions);

      for (final instruction in sampleInstructions) {
        expect(find.text(instruction), findsOneWidget);
      }
    });

    testWidgets('WT18.4 - Starts instruction numbering from one', (
      tester,
    ) async {
      await pumpInstructions(tester, ['Prepare the vegetables.']);

      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('WT18.5 - Displays sequential step numbers', (tester) async {
      await pumpInstructions(tester, sampleInstructions);

      for (int i = 1; i <= sampleInstructions.length; i++) {
        expect(find.text('$i'), findsOneWidget);
      }
    });

    testWidgets('WT18.6 - Displays one card per instruction', (tester) async {
      await pumpInstructions(tester, sampleInstructions);

      expect(find.byType(Card), findsNWidgets(sampleInstructions.length));
    });

    testWidgets('WT18.7 - Preserves instruction order', (tester) async {
      await pumpInstructions(tester, sampleInstructions);

      for (int i = 0; i < sampleInstructions.length - 1; i++) {
        final currentPosition = tester.getTopLeft(
          find.text(sampleInstructions[i]),
        );

        final nextPosition = tester.getTopLeft(
          find.text(sampleInstructions[i + 1]),
        );

        expect(currentPosition.dy, lessThan(nextPosition.dy));
      }
    });

    testWidgets('WT18.8 - Displays correct instruction numbers', (
      tester,
    ) async {
      await pumpInstructions(tester, sampleInstructions);

      for (int i = 0; i < sampleInstructions.length; i++) {
        final card = find.ancestor(
          of: find.text(sampleInstructions[i]),
          matching: find.byType(Card),
        );

        expect(
          find.descendant(of: card, matching: find.text('${i + 1}')),
          findsOneWidget,
        );
      }
    });

    testWidgets('WT18.9 - Displays empty instructions message', (tester) async {
      await pumpInstructions(tester, []);

      expect(find.text('No cooking instructions available.'), findsOneWidget);
    });

    testWidgets('WT18.10 - Displays heading for empty list', (tester) async {
      await pumpInstructions(tester, []);

      expect(find.text('Cooking Instructions'), findsOneWidget);
    });

    testWidgets('WT18.11 - Does not display step numbers for empty list', (
      tester,
    ) async {
      await pumpInstructions(tester, []);

      expect(find.text('1'), findsNothing);
    });

    testWidgets('WT18.12 - Hides empty message when instructions exist', (
      tester,
    ) async {
      await pumpInstructions(tester, sampleInstructions);

      expect(find.text('No cooking instructions available.'), findsNothing);
    });

    testWidgets('WT18.13 - Displays long cooking instructions', (tester) async {
      const longInstruction =
          'Wash and prepare all vegetables carefully before '
          'cutting them into small pieces. Heat the oil in a '
          'large pan and cook the vegetables until they '
          'become tender while stirring occasionally.';

      await pumpInstructions(tester, [longInstruction]);

      expect(find.text(longInstruction), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT18.14 - Displays instructions with punctuation', (
      tester,
    ) async {
      const instruction =
          'Add 1.5 cups of water, stir well, and cook for 10 minutes.';

      await pumpInstructions(tester, [instruction]);

      expect(find.text(instruction), findsOneWidget);
    });

    testWidgets('WT18.15 - Supports more than nine instructions', (
      tester,
    ) async {
      final instructions = List.generate(
        12,
        (index) => 'Cooking instruction ${index + 1}.',
      );

      await pumpInstructions(tester, instructions);

      expect(find.text('10'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.byType(Card), findsNWidgets(12));
    });

    testWidgets('WT18.16 - Scrolls to the final instruction', (tester) async {
      final instructions = List.generate(
        15,
        (index) => 'Cooking instruction ${index + 1}.',
      );

      await pumpInstructions(tester, instructions);

      final lastInstruction = find.text(instructions.last);

      await tester.ensureVisible(lastInstruction);
      await tester.pumpAndSettle();

      expect(lastInstruction.hitTestable(), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT18.17 - Displays updated instructions', (tester) async {
      await pumpInstructions(tester, ['Prepare the vegetables.']);

      expect(find.text('Prepare the vegetables.'), findsOneWidget);

      await pumpInstructions(tester, ['Prepare the pasta.']);

      expect(find.text('Prepare the pasta.'), findsOneWidget);

      expect(find.text('Prepare the vegetables.'), findsNothing);
    });

    testWidgets('WT18.18 - Updates instruction count correctly', (
      tester,
    ) async {
      await pumpInstructions(tester, sampleInstructions);

      expect(find.byType(Card), findsNWidgets(6));

      await pumpInstructions(tester, [
        'Prepare the ingredients.',
        'Cook and serve.',
      ]);

      expect(find.byType(Card), findsNWidgets(2));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsNothing);
    });

    testWidgets('WT18.19 - Preserves original instruction data', (
      tester,
    ) async {
      final instructions = List<String>.of(sampleInstructions);

      await pumpInstructions(tester, instructions);

      expect(instructions, orderedEquals(sampleInstructions));
    });

    testWidgets('WT18.20 - Renders without exceptions', (tester) async {
      await pumpInstructions(tester, sampleInstructions);

      expect(tester.takeException(), isNull);
    });
  });
}
