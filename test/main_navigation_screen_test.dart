import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';
import 'package:smart_cook/views/navigation/placeholder_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';
import 'package:smart_cook/views/recipes/recipe_collection_screen.dart';

Widget buildTestApp() {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: const MainNavigationScreen(),
  );
}

Finder navigationTab(String label) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
}

int selectedIndex(WidgetTester tester) {
  return tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
}

Future<void> selectTab(WidgetTester tester, String label) async {
  await tester.tap(navigationTab(label));
  await tester.pumpAndSettle();
}

Future<void> tapHomeAction(WidgetTester tester, String label) async {
  final finder = find.descendant(
    of: find.byType(HomeScreen),
    matching: find.text(label),
  );

  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void expectSelectedScreen(WidgetTester tester, int index, String title) {
  expect(selectedIndex(tester), index);

  final navigationStack = find.byWidgetPredicate(
    (widget) =>
        widget is IndexedStack &&
        widget.children.length == 5 &&
        widget.children.first is HomeScreen,
  );

  expect(navigationStack, findsOneWidget);

  final stack = tester.widget<IndexedStack>(navigationStack);

  expect(stack.index, index);

  if (index == 1) {
    expect(find.byType(RecipeCollectionScreen), findsOneWidget);
    expect(find.text(title), findsOneWidget);
  } else {
    final screen = stack.children[index];

    expect(screen, isA<PlaceholderScreen>());
    expect((screen as PlaceholderScreen).title, title);
  }

  expect(tester.takeException(), isNull);
}

void main() {
  group('Main Navigation Widget Tests', () {
    testWidgets('WT13.1 - Initial Home Screen display', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(selectedIndex(tester), 0);
      expect(find.text('Hello, Chef!'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.2 - Navigation destinations display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(NavigationDestination), findsNWidgets(5));

      for (final label in [
        'Home',
        'Recipes',
        'Ingredients',
        'Favourites',
        'My Recipes',
      ]) {
        expect(navigationTab(label), findsOneWidget);
      }
    });

    testWidgets('WT13.3 - Recipes tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      expectSelectedScreen(tester, 1, 'Recipe Collection');
    });

    testWidgets('WT13.4 - Ingredients tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Ingredients');

      expectSelectedScreen(tester, 2, 'My Ingredients');
    });

    testWidgets('WT13.5 - Favourites tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Favourites');

      expectSelectedScreen(tester, 3, 'Favourites');
    });

    testWidgets('WT13.6 - My Recipes tab navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'My Recipes');

      expectSelectedScreen(tester, 4, 'My Recipes');
    });

    testWidgets('WT13.7 - Return to Home', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'Home');

      expect(selectedIndex(tester), 0);
      expect(find.text('Hello, Chef!'), findsOneWidget);
    });

    testWidgets('WT13.8 - Ingredients Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'Ingredients');

      expectSelectedScreen(tester, 2, 'My Ingredients');
    });

    testWidgets('WT13.9 - My Recipes Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'My Recipes');

      expectSelectedScreen(tester, 4, 'My Recipes');
    });

    testWidgets('WT13.10 - Favourites Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'Favourites');

      expectSelectedScreen(tester, 3, 'Favourites');
    });

    testWidgets('WT13.11 - Browse Recipes Card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'Browse Recipes');

      expectSelectedScreen(tester, 1, 'Recipe Collection');
    });

    testWidgets('WT13.12 - View All navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapHomeAction(tester, 'View All');

      expectSelectedScreen(tester, 1, 'Recipe Collection');
    });

    testWidgets('WT13.13 - Repeated tab switching', (tester) async {
      await tester.pumpWidget(buildTestApp());

      for (var i = 0; i < 3; i++) {
        await selectTab(tester, 'Recipes');
        expect(selectedIndex(tester), 1);

        await selectTab(tester, 'Ingredients');
        expect(selectedIndex(tester), 2);

        await selectTab(tester, 'Favourites');
        expect(selectedIndex(tester), 3);

        await selectTab(tester, 'My Recipes');
        expect(selectedIndex(tester), 4);

        await selectTab(tester, 'Home');
        expect(selectedIndex(tester), 0);
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.14 - Scroll position preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final scrollable = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.ensureVisible(find.byType(KitchenSummaryCard).last);
      await tester.pumpAndSettle();

      final initialOffset = tester
          .state<ScrollableState>(scrollable)
          .position
          .pixels;

      expect(initialOffset, greaterThan(0));

      await selectTab(tester, 'Recipes');
      await selectTab(tester, 'Home');

      final restoredOffset = tester
          .state<ScrollableState>(scrollable)
          .position
          .pixels;

      expect(restoredOffset, closeTo(initialOffset, 0.1));
    });

    testWidgets('WT13.15 - Selected tab tapped again', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Ingredients');
      await selectTab(tester, 'Ingredients');

      expectSelectedScreen(tester, 2, 'My Ingredients');
    });

    testWidgets('WT13.16 - Recipe search state preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      await tester.enterText(find.byType(TextField), 'Rice');
      await tester.pumpAndSettle();

      expect(find.text('1 recipe found'), findsOneWidget);

      await selectTab(tester, 'Home');
      await selectTab(tester, 'Recipes');

      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.controller!.text, 'Rice');
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.17 - Recipe category state preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      final lunchChip = find.widgetWithText(ChoiceChip, 'Lunch');

      await tester.ensureVisible(lunchChip);
      await tester.tap(lunchChip);
      await tester.pumpAndSettle();

      await selectTab(tester, 'Ingredients');
      await selectTab(tester, 'Recipes');

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Lunch'),
      );

      expect(chip.selected, isTrue);
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT13.18 - Empty result state preservation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTab(tester, 'Recipes');

      await tester.enterText(find.byType(TextField), 'Pizza');
      await tester.pumpAndSettle();

      expect(find.text('No Recipes Found'), findsOneWidget);

      await selectTab(tester, 'Favourites');
      await selectTab(tester, 'Recipes');

      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.controller!.text, 'Pizza');
      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 recipes found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
