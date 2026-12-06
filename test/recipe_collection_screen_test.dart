import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/recipe_collection_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/recipes/recipe_collection_screen.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';
import 'package:smart_cook/widgets/recipe/recipe_search_bar.dart';
import 'package:smart_cook/widgets/recipe/recipe_filter_section.dart';
import 'package:smart_cook/widgets/common/empty_state.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';

Widget buildTestApp() {
  return ChangeNotifierProvider(
    create: (_) => RecipeCollectionController(),
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const RecipeCollectionScreen(),
    ),
  );
}

Future<void> enterSearch(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> selectDifficulty(WidgetTester tester, String value) async {
  await tapVisible(tester, find.byType(DropdownButtonFormField<String>));

  await tester.tap(find.text(value).last);
  await tester.pumpAndSettle();
}

Future<void> selectTime(WidgetTester tester, String value) async {
  await tapVisible(tester, find.byType(DropdownButtonFormField<int>));

  await tester.tap(find.text(value).last);
  await tester.pumpAndSettle();
}

void main() {
  group('Recipe Collection Screen Widget Tests', () {
    testWidgets('WT15.1 - Initial screen display', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Recipe Collection'), findsOneWidget);
      expect(find.text('Discover your next delicious meal.'), findsOneWidget);
      expect(find.byType(RecipeSearchBar), findsOneWidget);
      expect(find.byType(RecipeFilterSection), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT15.2 - Initial recipe display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsOneWidget);
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.3 - Search field display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search recipes...'), findsOneWidget);
    });

    testWidgets('WT15.4 - Category chips display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(ChoiceChip), findsNWidgets(3));

      for (final category in ['All', 'Dinner', 'Lunch']) {
        expect(find.widgetWithText(ChoiceChip, category), findsOneWidget);
      }
    });

    testWidgets('WT15.5 - Default category selection', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'All'),
      );

      expect(chip.selected, isTrue);
    });

    testWidgets('WT15.6 - Filter dropdown display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<int>), findsOneWidget);
      expect(find.text('Difficulty'), findsOneWidget);
      expect(find.text('Total Time'), findsOneWidget);
    });

    testWidgets('WT15.7 - Search for rice', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Rice');

      expect(find.byType(RecipeCard), findsOneWidget);
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.8 - Search for pasta', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Pasta');

      expect(find.text('Vegetable Pasta'), findsOneWidget);
      expect(find.text('Vegetable Fried Rice'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.9 - Case-insensitive search', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'RICE');

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.10 - Search with whitespace', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, ' Rice ');

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.11 - Empty search results', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Pizza');

      expect(find.byType(RecipeCard), findsNothing);
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.12 - Clear search', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Rice');

      await tapVisible(tester, find.byTooltip('Clear search'));

      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.controller!.text, '');
      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.13 - Lunch category filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.14 - Dinner category filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Dinner'));

      expect(find.text('Vegetable Pasta'), findsOneWidget);
      expect(find.text('Vegetable Fried Rice'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.15 - Reset category filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'All'));

      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.16 - Easy difficulty filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectDifficulty(tester, 'Easy');

      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.17 - Medium difficulty filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectDifficulty(tester, 'Medium');

      expect(find.byType(RecipeCard), findsNothing);
      expect(find.text('No Recipes Found'), findsOneWidget);
    });

    testWidgets('WT15.18 - Hard difficulty filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectDifficulty(tester, 'Hard');

      expect(find.text('0 recipes found'), findsOneWidget);
      expect(find.byType(EmptyState), findsOneWidget);
    });

    testWidgets('WT15.19 - Maximum time filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTime(tester, '15 min or less');

      expect(find.text('0 recipes found'), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);
    });

    testWidgets('WT15.20 - Inclusive time boundary', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await selectTime(tester, '30 min or less');

      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.21 - Combined filters', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      await selectDifficulty(tester, 'Easy');
      await selectTime(tester, '30 min or less');

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.22 - Search with category filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Rice');

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT15.23 - Conflicting search and filter', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Rice');

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Dinner'));

      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.24 - Clear filters initially disabled', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Clear filters'),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('WT15.25 - Clear filters becomes enabled', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Clear filters'),
      );

      expect(button.onPressed, isNotNull);
    });

    testWidgets('WT15.26 - Clear all filters', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Rice');

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      await selectDifficulty(tester, 'Easy');
      await selectTime(tester, '30 min or less');

      await tapVisible(
        tester,
        find.widgetWithText(TextButton, 'Clear filters'),
      );

      final field = tester.widget<TextField>(find.byType(TextField));

      final context = tester.element(find.byType(RecipeCollectionScreen));

      final controller = context.read<RecipeCollectionController>();

      expect(field.controller!.text, '');
      expect(controller.selectedCategory, 'All');
      expect(controller.selectedDifficulty, 'All');
      expect(controller.maximumTime, isNull);
      expect(controller.hasActiveFilters, isFalse);
      expect(find.byType(RecipeCard), findsNWidgets(2));
    });

    testWidgets('WT15.27 - Empty state recovery', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await enterSearch(tester, 'Pizza');

      final clearButton = find.descendant(
        of: find.byType(EmptyState),
        matching: find.text('Clear filters'),
      );

      await tapVisible(tester, clearButton);

      expect(find.byType(EmptyState), findsNothing);
      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT15.28 - Clear search preserves category', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Lunch'));

      await enterSearch(tester, 'Rice');

      await tapVisible(tester, find.byTooltip('Clear search'));

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Lunch'),
      );

      expect(chip.selected, isTrue);
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsNothing);
    });

    testWidgets('WT15.29 - Recipe card navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.text('Vegetable Fried Rice'));
      await tester.pumpAndSettle();

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);
      expect(find.text('Recipe Details'), findsOneWidget);
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(RecipeCollectionScreen), findsOneWidget);
      expect(find.byType(RecipeDetailsScreen), findsNothing);
    });

    testWidgets('WT15.30 - Favourite button interaction', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.byTooltip('Add to favourites').first);

      expect(
        find.text('Favourite functionality will be available soon.'),
        findsOneWidget,
      );
    });
  });
}
