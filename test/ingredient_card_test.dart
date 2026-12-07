import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/widgets/ingredient/ingredient_card.dart';

void main() {
  IngredientModel createIngredient({
    String name = 'Carrot',
    double quantity = 200,
    String unit = 'g',
  }) {
    return IngredientModel(
      id: 'ingredient_001',
      name: name,
      normalizedName: IngredientModel.normalizeName(name),
      quantity: quantity,
      unit: unit,
    );
  }

  Future<void> pumpIngredientCard(
    WidgetTester tester, {
    IngredientModel? ingredient,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
    double width = 360,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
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
                      child: IngredientCard(
                        ingredient: ingredient ?? createIngredient(),
                        onEdit: onEdit ?? () {},
                        onDelete: onDelete ?? () {},
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('Ingredient card display', () {
    testWidgets('WT25.1 - Displays ingredient name', (tester) async {
      await pumpIngredientCard(tester);

      expect(find.text('Carrot'), findsOneWidget);
    });

    testWidgets('WT25.2 - Displays quantity and unit', (tester) async {
      await pumpIngredientCard(tester);

      expect(find.text('200 g'), findsOneWidget);
    });

    testWidgets('WT25.3 - Displays ingredient icon', (tester) async {
      await pumpIngredientCard(tester);

      expect(find.byIcon(Icons.eco_outlined), findsOneWidget);
    });

    testWidgets('WT25.4 - Displays card container', (tester) async {
      await pumpIngredientCard(tester);

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('WT25.5 - Displays edit action', (tester) async {
      await pumpIngredientCard(tester);

      expect(find.byTooltip('Edit ingredient'), findsOneWidget);
    });

    testWidgets('WT25.6 - Displays delete action', (tester) async {
      await pumpIngredientCard(tester);

      expect(find.byTooltip('Delete ingredient'), findsOneWidget);
    });
  });

  group('Quantity and unit formatting', () {
    testWidgets('WT25.7 - Displays whole number without decimal zeros', (
      tester,
    ) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(quantity: 500.0, unit: 'ml'),
      );

      expect(find.text('500 ml'), findsOneWidget);
    });

    testWidgets('WT25.8 - Displays decimal quantity', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Rice', quantity: 1.5, unit: 'cup'),
      );

      expect(find.text('1.5 cups'), findsOneWidget);
    });

    testWidgets('WT25.9 - Displays quantity with two decimal places', (
      tester,
    ) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(quantity: 0.35, unit: 'kg'),
      );

      expect(find.text('0.35 kg'), findsOneWidget);
    });

    testWidgets('WT25.10 - Rounds quantity to two decimal places', (
      tester,
    ) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(quantity: 1.234, unit: 'kg'),
      );

      expect(find.text('1.23 kg'), findsOneWidget);
    });

    testWidgets('WT25.11 - Displays very small positive quantity', (
      tester,
    ) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Salt', quantity: 0.001),
      );

      expect(find.text('<0.01 g'), findsOneWidget);
    });

    testWidgets('WT25.12 - Displays singular piece unit', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Egg', quantity: 1, unit: 'piece'),
      );

      expect(find.text('1 piece'), findsOneWidget);
    });

    testWidgets('WT25.13 - Displays plural piece unit', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Egg', quantity: 4, unit: 'piece'),
      );

      expect(find.text('4 pieces'), findsOneWidget);
    });

    testWidgets('WT25.14 - Displays singular cup unit', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Rice', quantity: 1, unit: 'cup'),
      );

      expect(find.text('1 cup'), findsOneWidget);
    });

    testWidgets('WT25.15 - Displays plural clove unit', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(
          name: 'Garlic',
          quantity: 3,
          unit: 'clove',
        ),
      );

      expect(find.text('3 cloves'), findsOneWidget);
    });

    testWidgets('WT25.16 - Displays plural pinch unit', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Salt', quantity: 2, unit: 'pinch'),
      );

      expect(find.text('2 pinches'), findsOneWidget);
    });

    testWidgets('WT25.17 - Displays plural slice unit', (tester) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Bread', quantity: 4, unit: 'slice'),
      );

      expect(find.text('4 slices'), findsOneWidget);
    });

    testWidgets('WT25.18 - Preserves standard measurement unit', (
      tester,
    ) async {
      await pumpIngredientCard(
        tester,
        ingredient: createIngredient(name: 'Milk', quantity: 2, unit: 'l'),
      );

      expect(find.text('2 l'), findsOneWidget);
    });
  });

  group('Ingredient card actions', () {
    testWidgets('WT25.19 - Executes edit callback', (tester) async {
      var editCount = 0;

      await pumpIngredientCard(
        tester,
        onEdit: () {
          editCount++;
        },
      );

      await tester.tap(find.byTooltip('Edit ingredient'));

      await tester.pumpAndSettle();

      expect(editCount, 1);
    });

    testWidgets('WT25.20 - Executes delete callback', (tester) async {
      var deleteCount = 0;

      await pumpIngredientCard(
        tester,
        onDelete: () {
          deleteCount++;
        },
      );

      await tester.tap(find.byTooltip('Delete ingredient'));

      await tester.pumpAndSettle();

      expect(deleteCount, 1);
    });

    testWidgets('WT25.21 - Keeps edit and delete callbacks independent', (
      tester,
    ) async {
      var editCount = 0;
      var deleteCount = 0;

      await pumpIngredientCard(
        tester,
        onEdit: () {
          editCount++;
        },
        onDelete: () {
          deleteCount++;
        },
      );

      await tester.tap(find.byTooltip('Edit ingredient'));

      await tester.pumpAndSettle();

      expect(editCount, 1);
      expect(deleteCount, 0);

      await tester.tap(find.byTooltip('Delete ingredient'));

      await tester.pumpAndSettle();

      expect(editCount, 1);
      expect(deleteCount, 1);
    });

    testWidgets('WT25.22 - Supports repeated edit actions', (tester) async {
      var editCount = 0;

      await pumpIngredientCard(
        tester,
        onEdit: () {
          editCount++;
        },
      );

      for (var index = 0; index < 3; index++) {
        await tester.tap(find.byTooltip('Edit ingredient'));

        await tester.pumpAndSettle();
      }

      expect(editCount, 3);
    });
  });

  group('Responsive layout and accessibility', () {
    testWidgets('WT25.23 - Supports standard card width', (tester) async {
      await pumpIngredientCard(tester, width: 360);

      expect(tester.takeException(), isNull);
      expect(find.text('Carrot'), findsOneWidget);
    });

    testWidgets('WT25.24 - Supports narrow card width', (tester) async {
      await pumpIngredientCard(tester, width: 240);

      expect(tester.takeException(), isNull);
      expect(find.text('Carrot'), findsOneWidget);

      expect(find.byTooltip('Edit ingredient'), findsOneWidget);

      expect(find.byTooltip('Delete ingredient'), findsOneWidget);
    });

    testWidgets('WT25.25 - Supports wide card width', (tester) async {
      await pumpIngredientCard(tester, width: 600);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT25.26 - Supports long ingredient name', (tester) async {
      const name = 'Fresh Organic Green Vegetables';

      await pumpIngredientCard(
        tester,
        width: 300,
        ingredient: createIngredient(name: name),
      );

      expect(find.text(name), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT25.27 - Supports increased text scaling', (tester) async {
      await pumpIngredientCard(tester, textScale: 1.5);

      expect(tester.takeException(), isNull);
      expect(find.text('Carrot'), findsOneWidget);
    });

    testWidgets('WT25.28 - Supports narrow width and large text', (
      tester,
    ) async {
      await pumpIngredientCard(
        tester,
        width: 240,
        textScale: 2,
        ingredient: createIngredient(name: 'Fresh Organic Green Vegetables'),
      );

      expect(tester.takeException(), isNull);

      expect(find.byTooltip('Edit ingredient'), findsOneWidget);

      expect(find.byTooltip('Delete ingredient'), findsOneWidget);
    });

    testWidgets('WT25.29 - Edit action has accessible touch size', (
      tester,
    ) async {
      await pumpIngredientCard(tester);

      final size = tester.getSize(find.byTooltip('Edit ingredient'));

      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('WT25.30 - Delete action has accessible touch size', (
      tester,
    ) async {
      await pumpIngredientCard(tester);

      final size = tester.getSize(find.byTooltip('Delete ingredient'));

      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
