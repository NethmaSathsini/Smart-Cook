import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/constants/app_colors.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recommendation_result_model.dart';
import 'package:smart_cook/widgets/ingredient/ingredient_match_widget.dart';
import 'package:smart_cook/widgets/recipe/recommendation_card.dart';

RecommendationResultModel createResult({
  String name = 'Vegetable Fried Rice',
  String source = 'default',
  String imagePath = '',
  String difficulty = 'Easy',
  int servings = 2,
  List<String> matched = const ['Rice', 'Carrot', 'Oil', 'Salt'],
  List<String> missing = const ['Egg'],
}) {
  return RecommendationResultModel(
    recipe: RecipeModel(
      id: 'recipe_001',
      name: name,
      description: 'A recipe used for widget testing.',
      category: 'Lunch',
      difficulty: difficulty,
      prepTime: 10,
      cookTime: 15,
      servings: servings,
      imagePath: imagePath,
      ingredients: [],
      instructions: ['Prepare the ingredients.'],
      source: source,
      ownerId: source == 'personal' ? 'test_user' : null,
    ),
    matchedIngredients: matched,
    missingIngredients: missing,
  );
}

Future<void> pumpCard(
  WidgetTester tester, {
  RecommendationResultModel? result,
  VoidCallback? onViewRecipe,
  double width = 400,
  double textScale = 1.0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: width,
                child: RecommendationCard(
                  result: result ?? createResult(),
                  onViewRecipe: onViewRecipe ?? () {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

Finder findPlaceholder() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Icon &&
        widget.icon == Icons.restaurant_menu &&
        widget.size == 36,
  );
}

void main() {
  group('Recommendation Card Recipe Information Tests', () {
    testWidgets('RWC01 - Displays recipe name', (tester) async {
      await pumpCard(tester);

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
    });

    testWidgets('RWC02 - Displays default recipe label', (tester) async {
      await pumpCard(tester);

      expect(find.text('Default Recipe'), findsOneWidget);
    });

    testWidgets('RWC03 - Displays personal recipe label', (tester) async {
      await pumpCard(tester, result: createResult(source: 'personal'));

      expect(find.text('Personal Recipe'), findsOneWidget);
      expect(find.text('Default Recipe'), findsNothing);
    });

    testWidgets('RWC04 - Displays total cooking time', (tester) async {
      await pumpCard(tester);

      expect(find.text('25 min'), findsOneWidget);
    });

    testWidgets('RWC05 - Displays recipe difficulty', (tester) async {
      await pumpCard(tester);

      expect(find.text('Easy'), findsOneWidget);
    });

    testWidgets('RWC06 - Displays medium difficulty', (tester) async {
      await pumpCard(tester, result: createResult(difficulty: 'Medium'));

      expect(find.text('Medium'), findsOneWidget);
    });

    testWidgets('RWC07 - Displays serving size', (tester) async {
      await pumpCard(tester);

      expect(find.text('2 servings'), findsOneWidget);
    });

    testWidgets('RWC08 - Displays updated serving size', (tester) async {
      await pumpCard(tester, result: createResult(servings: 6));

      expect(find.text('6 servings'), findsOneWidget);
    });
  });

  group('Recommendation Card Image Tests', () {
    testWidgets('RWC09 - Displays placeholder for empty image', (tester) async {
      await pumpCard(tester);

      expect(findPlaceholder(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC10 - Handles whitespace-only image path', (tester) async {
      await pumpCard(tester, result: createResult(imagePath: '   '));

      expect(findPlaceholder(), findsOneWidget);
    });

    testWidgets('RWC11 - Handles invalid image path', (tester) async {
      await pumpCard(
        tester,
        result: createResult(
          imagePath: 'assets/images/recipes/nonexistent.png',
        ),
      );

      expect(findPlaceholder(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC12 - Uses an 80 by 80 recipe image area', (tester) async {
      await pumpCard(tester);

      final imageArea = find.ancestor(
        of: findPlaceholder(),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == 80 && widget.height == 80,
        ),
      );

      expect(imageArea, findsOneWidget);
    });
  });

  group('Recommendation Card Match Information Tests', () {
    testWidgets('RWC13 - Displays ingredient match component', (tester) async {
      await pumpCard(tester);

      expect(find.byType(IngredientMatchWidget), findsOneWidget);
      expect(find.text('Ingredient Match'), findsOneWidget);
    });

    testWidgets('RWC14 - Displays 80 percent match', (tester) async {
      await pumpCard(tester);

      expect(find.text('80% Match'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
    });

    testWidgets('RWC15 - Displays High Match label', (tester) async {
      await pumpCard(tester);

      expect(find.text('High Match'), findsOneWidget);
    });

    testWidgets('RWC16 - Displays Full Match label', (tester) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice', 'Salt'], missing: []),
      );

      expect(find.text('Full Match'), findsOneWidget);
      expect(find.text('100% Match'), findsOneWidget);
    });

    testWidgets('RWC17 - Displays Medium Match label', (tester) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice'], missing: ['Egg']),
      );

      expect(find.text('Medium Match'), findsOneWidget);
      expect(find.text('50% Match'), findsOneWidget);
    });

    testWidgets('RWC18 - Displays Low Match label', (tester) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice'], missing: ['Egg', 'Salt']),
      );

      expect(find.text('Low Match'), findsOneWidget);
      expect(find.text('33% Match'), findsOneWidget);
    });

    testWidgets('RWC19 - Displays available ingredient count', (tester) async {
      await pumpCard(tester);

      expect(find.text('Available Ingredients (4)'), findsOneWidget);
    });

    testWidgets('RWC20 - Displays missing ingredient count', (tester) async {
      await pumpCard(tester);

      expect(find.text('Missing Ingredients (1)'), findsOneWidget);
    });

    testWidgets('RWC21 - Displays available ingredient names', (tester) async {
      await pumpCard(tester);

      expect(find.text('Rice'), findsOneWidget);
      expect(find.text('Carrot'), findsOneWidget);
      expect(find.text('Oil'), findsOneWidget);
      expect(find.text('Salt'), findsOneWidget);
    });

    testWidgets('RWC22 - Displays missing ingredient names', (tester) async {
      await pumpCard(tester);

      expect(find.text('Egg'), findsOneWidget);
    });

    testWidgets('RWC23 - Displays full match availability message', (
      tester,
    ) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice', 'Salt'], missing: []),
      );

      expect(
        find.text('All required ingredient types are available!'),
        findsOneWidget,
      );
    });

    testWidgets('RWC24 - Displays ingredient matching limitation', (
      tester,
    ) async {
      await pumpCard(tester);

      expect(
        find.text('Matching is based on ingredient types, not quantities.'),
        findsOneWidget,
      );
    });

    testWidgets('RWC25 - Displays matched and total ingredient counts', (
      tester,
    ) async {
      await pumpCard(tester);

      expect(find.text('4 of 5 ingredient types available'), findsOneWidget);
    });
  });

  group('Recommendation Card Colour Tests', () {
    testWidgets('RWC26 - Uses green for full matches', (tester) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice'], missing: []),
      );

      final label = tester.widget<Text>(find.text('Full Match'));

      expect(label.style?.color, AppColors.success);
    });

    testWidgets('RWC27 - Uses green for high matches', (tester) async {
      await pumpCard(tester);

      final label = tester.widget<Text>(find.text('High Match'));

      expect(label.style?.color, AppColors.success);
    });

    testWidgets('RWC28 - Uses amber for medium matches', (tester) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice'], missing: ['Salt']),
      );

      final label = tester.widget<Text>(find.text('Medium Match'));

      expect(label.style?.color, const Color(0xFF946200));
    });

    testWidgets('RWC29 - Uses red for low matches', (tester) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice'], missing: ['Salt', 'Egg']),
      );

      final label = tester.widget<Text>(find.text('Low Match'));

      expect(label.style?.color, AppColors.error);
    });

    testWidgets('RWC30 - Match label and component colours agree', (
      tester,
    ) async {
      await pumpCard(tester);

      final label = tester.widget<Text>(find.text('High Match'));

      final component = tester.widget<IngredientMatchWidget>(
        find.byType(IngredientMatchWidget),
      );

      expect(label.style?.color, component.matchColor);
    });
  });

  group('Recommendation Card Progress Indicator Tests', () {
    testWidgets('RWC31 - Displays linear progress indicator', (tester) async {
      await pumpCard(tester);

      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(progress.value, closeTo(0.8, 0.0001));
      expect(progress.color, AppColors.success);
    });

    testWidgets('RWC32 - Displays circular progress indicator', (tester) async {
      await pumpCard(tester);

      final progress = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );

      expect(progress.value, closeTo(0.8, 0.0001));
    });

    testWidgets('RWC33 - Displays accessible progress information', (
      tester,
    ) async {
      await pumpCard(tester);

      final progress = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );

      expect(progress.semanticsLabel, 'Ingredient match');
      expect(progress.semanticsValue, '80%');
    });

    testWidgets('RWC34 - Displays consistent rounded percentage', (
      tester,
    ) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice', 'Oil'], missing: ['Egg']),
      );

      expect(find.text('66% Match'), findsOneWidget);
      expect(find.text('66%'), findsOneWidget);
      expect(find.text('67% Match'), findsNothing);

      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(progress.value, closeTo(2 / 3, 0.0001));
    });

    testWidgets('RWC35 - Uses correct full match progress value', (
      tester,
    ) async {
      await pumpCard(
        tester,
        result: createResult(matched: ['Rice'], missing: []),
      );

      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(progress.value, 1.0);
    });
  });

  group('Recommendation Card Interaction Tests', () {
    testWidgets('RWC36 - Displays View Recipe button', (tester) async {
      await pumpCard(tester);

      expect(find.text('View Recipe'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('RWC37 - View Recipe button is enabled', (tester) async {
      await pumpCard(tester);

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

      expect(button.onPressed, isNotNull);
    });

    testWidgets('RWC38 - Invokes View Recipe callback', (tester) async {
      var callbackCount = 0;

      await pumpCard(tester, onViewRecipe: () => callbackCount++);

      await tester.ensureVisible(find.text('View Recipe'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View Recipe'));
      await tester.pumpAndSettle();

      expect(callbackCount, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('Recommendation Card Responsive Layout Tests', () {
    testWidgets('RWC39 - Renders at standard mobile width', (tester) async {
      await pumpCard(tester, width: 360);

      expect(find.byType(RecommendationCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC40 - Renders at narrow mobile width', (tester) async {
      await pumpCard(tester, width: 280);

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC41 - Renders at tablet width', (tester) async {
      await pumpCard(tester, width: 600);

      expect(find.byType(RecommendationCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC42 - Handles increased text scaling', (tester) async {
      await pumpCard(tester, width: 360, textScale: 1.5);

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC43 - Handles long recipe names', (tester) async {
      const longName = 'Homemade Vegetable Fried Rice with Fresh Green Peas';

      await pumpCard(tester, width: 320, result: createResult(name: longName));

      expect(find.text(longName), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC44 - Handles long ingredient names', (tester) async {
      const ingredient = 'Freshly Ground Organic Black Pepper';

      await pumpCard(
        tester,
        width: 320,
        result: createResult(matched: ['Rice'], missing: [ingredient]),
      );

      expect(find.text(ingredient), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RWC45 - Handles empty ingredient lists safely', (
      tester,
    ) async {
      await pumpCard(
        tester,
        result: createResult(matched: [], missing: []),
      );

      expect(find.text('0% Match'), findsOneWidget);
      expect(find.text('No Match'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
