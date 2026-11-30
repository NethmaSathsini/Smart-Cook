import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';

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
  });
}
