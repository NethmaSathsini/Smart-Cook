import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';
import 'package:smart_cook/views/recipes/recipe_collection_screen.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';
import 'package:smart_cook/widgets/common/empty_state.dart';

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
  });
}
