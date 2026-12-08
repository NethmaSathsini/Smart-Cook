import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/recommendations_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/views/recommendations/recommendations_screen.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';
import 'package:smart_cook/widgets/recipe/recommendation_card.dart';

RecipeModel createRecipe({
  required String id,
  required String name,
  required List<String> ingredients,
  String source = 'default',
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'A recipe used for screen testing.',
    category: 'Lunch',
    difficulty: 'Easy',
    prepTime: 10,
    cookTime: 15,
    servings: 2,
    imagePath: '',
    ingredients: ingredients.map((name) {
      return RecipeIngredientModel(
        name: name,
        normalizedName: name.toLowerCase(),
        quantity: 1.0,
        unit: 'g',
      );
    }).toList(),
    instructions: ['Prepare the ingredients.', 'Cook and serve.'],
    source: source,
    ownerId: source == 'personal' ? 'test_user' : null,
  );
}

Future<void> pumpScreen(
  WidgetTester tester,
  RecommendationsController controller, {
  Size size = const Size(800, 1600),
  double textScale = 1.0,
}) async {
  await tester.binding.setSurfaceSize(size);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: const RecommendationsScreen(),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder filterChip(String label) {
  return find.widgetWithText(ChoiceChip, label);
}

void main() {
  late RecipeModel fullRecipe;
  late RecipeModel highRecipe;
  late RecipeModel mediumRecipe;
  late RecipeModel lowRecipe;
  late RecipeModel noMatchRecipe;
  late RecipeModel personalRecipe;

  setUp(() {
    fullRecipe = createRecipe(
      id: 'r1',
      name: 'Full Recipe',
      ingredients: ['Rice', 'Oil'],
    );

    highRecipe = createRecipe(
      id: 'r2',
      name: 'High Recipe',
      ingredients: ['Rice', 'Oil', 'Salt', 'Carrot', 'Egg'],
    );

    mediumRecipe = createRecipe(
      id: 'r3',
      name: 'Medium Recipe',
      ingredients: ['Rice', 'Egg'],
    );

    lowRecipe = createRecipe(
      id: 'r4',
      name: 'Low Recipe',
      ingredients: ['Rice', 'Egg', 'Tomato'],
    );

    noMatchRecipe = createRecipe(
      id: 'r5',
      name: 'No Match Recipe',
      ingredients: ['Banana'],
    );

    personalRecipe = createRecipe(
      id: 'p1',
      name: 'Personal Rice Recipe',
      ingredients: ['Rice', 'Salt'],
      source: 'personal',
    );
  });

  RecommendationsController createController() {
    return RecommendationsController(
      availableIngredientNames: ['Rice', 'Oil', 'Salt', 'Carrot'],
      defaultRecipes: [
        fullRecipe,
        highRecipe,
        mediumRecipe,
        lowRecipe,
        noMatchRecipe,
      ],
      personalRecipes: [personalRecipe],
    );
  }

  group('Recommendations Screen Display Tests', () {
    testWidgets('RST01 - Displays screen title', (tester) async {
      await pumpScreen(tester, createController());

      expect(find.text('Recommendations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RST02 - Displays introduction', (tester) async {
      await pumpScreen(tester, createController());

      expect(find.text('What Can You Cook?'), findsOneWidget);
      expect(
        find.text(
          'Discover recipes based on the ingredients available in your kitchen.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('RST03 - Displays available ingredient count', (tester) async {
      await pumpScreen(tester, createController());

      expect(find.text('4 Available Ingredients'), findsOneWidget);
    });

    testWidgets('RST04 - Displays singular ingredient count', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Rice'],
          defaultRecipes: [fullRecipe],
        ),
      );

      expect(find.text('1 Available Ingredient'), findsOneWidget);
    });

    testWidgets('RST05 - Displays matching recipe summary', (tester) async {
      await pumpScreen(tester, createController());

      final summary = find.ancestor(
        of: find.text('Matching Recipes'),
        matching: find.byType(Card),
      );

      expect(
        find.descendant(of: summary, matching: find.text('5')),
        findsOneWidget,
      );
    });

    testWidgets('RST06 - Displays full match summary', (tester) async {
      await pumpScreen(tester, createController());

      final summary = find.ancestor(
        of: find.text('Full Matches'),
        matching: find.byType(Card),
      );

      expect(
        find.descendant(of: summary, matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('RST07 - Displays results heading and count', (tester) async {
      await pumpScreen(tester, createController());

      expect(find.text('Recommended Recipes'), findsOneWidget);
      expect(find.text('5 results'), findsOneWidget);
      expect(find.text('Sorted by highest ingredient match'), findsOneWidget);
    });

    testWidgets('RST08 - Displays recommendation cards', (tester) async {
      await pumpScreen(tester, createController());

      expect(find.byType(RecommendationCard), findsWidgets);
      expect(find.text('Full Recipe'), findsOneWidget);
    });

    testWidgets('RST09 - Displays highest matching recipe first', (
      tester,
    ) async {
      await pumpScreen(tester, createController());

      final card = tester.widget<RecommendationCard>(
        find.byType(RecommendationCard).first,
      );

      expect(card.result.recipe.id, 'r1');
      expect(card.result.matchPercentage, 100);
    });
  });

  group('Recommendations Screen Filter Tests', () {
    testWidgets('RST10 - Displays all supported filters', (tester) async {
      await pumpScreen(tester, createController());

      for (final filter in RecommendationsController.filters) {
        expect(filterChip(filter), findsOneWidget);
      }
    });

    testWidgets('RST11 - Selects All Matches initially', (tester) async {
      await pumpScreen(tester, createController());

      final chip = tester.widget<ChoiceChip>(filterChip('All Matches'));

      expect(chip.selected, isTrue);
      expect(find.text('Clear Filter'), findsNothing);
    });

    testWidgets('RST12 - Filters full matches', (tester) async {
      final controller = createController();

      await pumpScreen(tester, controller);
      await tapVisible(tester, filterChip('Full Match'));

      expect(controller.selectedFilter, 'Full Match');
      expect(find.text('2 results'), findsOneWidget);
      expect(find.text('Full Recipe'), findsOneWidget);
      expect(find.text('High Recipe'), findsNothing);
    });

    testWidgets('RST13 - Filters high matches', (tester) async {
      await pumpScreen(tester, createController());
      await tapVisible(tester, filterChip('High Match'));

      expect(find.text('1 result'), findsOneWidget);
      expect(find.text('High Recipe'), findsOneWidget);
      expect(find.text('Full Recipe'), findsNothing);
    });

    testWidgets('RST14 - Filters medium matches', (tester) async {
      await pumpScreen(tester, createController());
      await tapVisible(tester, filterChip('Medium Match'));

      expect(find.text('1 result'), findsOneWidget);
      expect(find.text('Medium Recipe'), findsOneWidget);
      expect(find.text('High Recipe'), findsNothing);
    });

    testWidgets('RST15 - Filters low matches', (tester) async {
      await pumpScreen(tester, createController());
      await tapVisible(tester, filterChip('Low Match'));

      expect(find.text('1 result'), findsOneWidget);
      expect(find.text('Low Recipe'), findsOneWidget);
      expect(find.text('Full Recipe'), findsNothing);
    });

    testWidgets('RST16 - Clears selected filter', (tester) async {
      final controller = createController();

      await pumpScreen(tester, controller);
      await tapVisible(tester, filterChip('Low Match'));
      await tapVisible(tester, find.text('Clear Filter'));

      expect(controller.selectedFilter, 'All Matches');
      expect(find.text('5 results'), findsOneWidget);
      expect(find.text('Clear Filter'), findsNothing);
    });

    testWidgets('RST17 - Switches between match filters', (tester) async {
      await pumpScreen(tester, createController());

      await tapVisible(tester, filterChip('High Match'));
      expect(find.text('High Recipe'), findsOneWidget);

      await tapVisible(tester, filterChip('Medium Match'));
      expect(find.text('Medium Recipe'), findsOneWidget);

      await tapVisible(tester, filterChip('All Matches'));
      expect(find.text('5 results'), findsOneWidget);
    });

    testWidgets('RST18 - Keeps summary counts when filtering', (tester) async {
      final controller = createController();

      await pumpScreen(tester, controller);
      await tapVisible(tester, filterChip('Low Match'));

      final summary = find.ancestor(
        of: find.text('Matching Recipes'),
        matching: find.byType(Card),
      );

      expect(
        find.descendant(of: summary, matching: find.text('5')),
        findsOneWidget,
      );

      expect(controller.recommendationCount, 5);
      expect(controller.resultCount, 1);
    });
  });

  group('Recommendations Screen Empty State Tests', () {
    testWidgets('RST19 - Handles no available ingredients', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(defaultRecipes: [fullRecipe]),
      );

      expect(find.text('No Ingredients Available'), findsOneWidget);
      expect(find.text('0 Available Ingredients'), findsOneWidget);
      expect(find.text('Go Back'), findsOneWidget);
      expect(find.byType(RecommendationCard), findsNothing);
    });

    testWidgets('RST20 - Handles no available recipes', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(availableIngredientNames: ['Rice']),
      );

      expect(find.text('No Recipes Available'), findsOneWidget);
      expect(find.byType(RecommendationCard), findsNothing);
    });

    testWidgets('RST21 - Handles no matching recipes', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Banana'],
          defaultRecipes: [fullRecipe],
        ),
      );

      expect(find.text('No Matching Recipes'), findsOneWidget);
      expect(find.text('Go Back'), findsOneWidget);
      expect(find.byType(RecommendationCard), findsNothing);
    });

    testWidgets('RST22 - Hides filters when no recommendations exist', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Banana'],
          defaultRecipes: [fullRecipe],
        ),
      );

      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text('Recommended Recipes'), findsNothing);
    });

    testWidgets('RST23 - Handles empty filtered results', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Rice', 'Oil'],
          defaultRecipes: [fullRecipe],
        ),
      );

      await tapVisible(tester, filterChip('Low Match'));

      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 results'), findsOneWidget);
      expect(find.byType(RecommendationCard), findsNothing);
    });

    testWidgets('RST24 - Restores results from filtered empty state', (
      tester,
    ) async {
      final controller = RecommendationsController(
        availableIngredientNames: ['Rice', 'Oil'],
        defaultRecipes: [fullRecipe],
      );

      await pumpScreen(tester, controller);
      await tapVisible(tester, filterChip('Low Match'));
      await tapVisible(tester, find.text('Clear Filter').last);

      expect(controller.selectedFilter, 'All Matches');
      expect(find.text('Full Recipe'), findsOneWidget);
      expect(find.text('No Recipes Found'), findsNothing);
    });
  });

  group('Recommendations Screen Navigation Tests', () {
    testWidgets('RST25 - Opens recipe details', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Rice', 'Oil'],
          defaultRecipes: [fullRecipe],
        ),
      );

      await tapVisible(tester, find.text('View Recipe'));

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RST26 - Opens the selected personal recipe', (tester) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Rice', 'Salt'],
          personalRecipes: [personalRecipe],
        ),
      );

      expect(find.text('Personal Recipe'), findsOneWidget);

      await tapVisible(tester, find.text('View Recipe'));

      final details = tester.widget<RecipeDetailsScreen>(
        find.byType(RecipeDetailsScreen),
      );

      expect(details.recipe.id, 'p1');
      expect(details.recipe.isPersonal, isTrue);
    });

    testWidgets('RST27 - Preserves filter after returning from details', (
      tester,
    ) async {
      final controller = createController();

      await pumpScreen(tester, controller);
      await tapVisible(tester, filterChip('High Match'));
      await tapVisible(tester, find.text('View Recipe'));

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(RecommendationsScreen), findsOneWidget);
      expect(controller.selectedFilter, 'High Match');
      expect(find.text('High Recipe'), findsOneWidget);
    });
  });

  group('Recommendations Screen State Management Tests', () {
    testWidgets('RST28 - Rebuilds after controller data changes', (
      tester,
    ) async {
      final controller = createController();

      await pumpScreen(tester, controller);

      controller.updateData(
        availableIngredientNames: ['Rice'],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      await tester.pumpAndSettle();

      expect(find.text('1 Available Ingredient'), findsOneWidget);
      expect(find.text('1 result'), findsOneWidget);
      expect(find.text('50% Match'), findsOneWidget);
    });

    testWidgets('RST29 - Rebuilds when ingredients become empty', (
      tester,
    ) async {
      final controller = createController();

      await pumpScreen(tester, controller);

      controller.updateData(
        availableIngredientNames: [],
        defaultRecipes: [fullRecipe],
        personalRecipes: [],
      );

      await tester.pumpAndSettle();

      expect(find.text('No Ingredients Available'), findsOneWidget);
      expect(find.byType(RecommendationCard), findsNothing);
    });

    testWidgets('RST30 - Rebuilds after external filter changes', (
      tester,
    ) async {
      final controller = createController();

      await pumpScreen(tester, controller);

      controller.updateFilter('High Match');
      await tester.pumpAndSettle();

      expect(find.text('High Recipe'), findsOneWidget);
      expect(find.text('1 result'), findsOneWidget);

      final chip = tester.widget<ChoiceChip>(filterChip('High Match'));

      expect(chip.selected, isTrue);
    });
  });

  group('Recommendations Screen Responsive Layout Tests', () {
    testWidgets('RST31 - Renders on standard mobile screen', (tester) async {
      await pumpScreen(tester, createController(), size: const Size(360, 800));

      expect(find.text('Recommendations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RST32 - Renders on narrow mobile screen', (tester) async {
      await pumpScreen(tester, createController(), size: const Size(320, 640));

      expect(find.text('Recommendations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RST33 - Handles increased text scaling', (tester) async {
      await pumpScreen(
        tester,
        createController(),
        size: const Size(360, 800),
        textScale: 1.5,
      );

      expect(find.text('Recommendations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RST34 - Renders on tablet screen', (tester) async {
      await pumpScreen(tester, createController(), size: const Size(768, 1024));

      expect(find.text('Recommendations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RST35 - Supports scrolling to recommendation cards', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        RecommendationsController(
          availableIngredientNames: ['Rice', 'Oil'],
          defaultRecipes: [fullRecipe],
        ),
        size: const Size(360, 800),
      );

      await tester.scrollUntilVisible(
        find.text('View Recipe'),
        250,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.pumpAndSettle();

      expect(find.text('View Recipe').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
