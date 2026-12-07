import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/constants/app_colors.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/widgets/recipe/personal_recipe_card.dart';

RecipeModel createRecipe({
  String name = 'Homemade Pancakes',
  String description = 'Soft and fluffy breakfast pancakes.',
  String difficulty = 'Easy',
  String imagePath = '',
  int prepTime = 10,
  int cookTime = 15,
  int servings = 2,
}) {
  return RecipeModel(
    id: 'personal_001',
    name: name,
    description: description,
    category: 'Breakfast',
    difficulty: difficulty,
    prepTime: prepTime,
    cookTime: cookTime,
    servings: servings,
    imagePath: imagePath,
    source: 'personal',
    ownerId: 'test_user',
    ingredients: const [
      RecipeIngredientModel(
        name: 'Flour',
        normalizedName: 'flour',
        quantity: 1,
        unit: 'cup',
      ),
    ],
    instructions: const ['Prepare the ingredients.', 'Cook and serve.'],
  );
}

Future<void> pumpRecipeCard(
  WidgetTester tester, {
  RecipeModel? recipe,
  VoidCallback? onView,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
  double width = 400,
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
                    child: PersonalRecipeCard(
                      recipe: recipe ?? createRecipe(),
                      onView: onView ?? () {},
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

void main() {
  group('Personal Recipe Card - Recipe Information', () {
    testWidgets('WT19.1 - Recipe name is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('Homemade Pancakes'), findsOneWidget);
    });

    testWidgets('WT19.2 - Recipe description is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('Soft and fluffy breakfast pancakes.'), findsOneWidget);
    });

    testWidgets('WT19.3 - Total cooking time is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('25 min'), findsOneWidget);
    });

    testWidgets('WT19.4 - Difficulty is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('Easy'), findsOneWidget);
    });

    testWidgets('WT19.5 - Serving size is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('2 servings'), findsOneWidget);
    });

    testWidgets('WT19.6 - Custom recipe information is displayed', (
      tester,
    ) async {
      await pumpRecipeCard(
        tester,
        recipe: createRecipe(
          name: 'Vegetable Soup',
          description: 'A healthy vegetable soup.',
          difficulty: 'Medium',
          prepTime: 15,
          cookTime: 30,
          servings: 4,
        ),
      );

      expect(find.text('Vegetable Soup'), findsOneWidget);
      expect(find.text('A healthy vegetable soup.'), findsOneWidget);
      expect(find.text('45 min'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('4 servings'), findsOneWidget);
    });
  });

  group('Personal Recipe Card - Difficulty Colours', () {
    testWidgets('WT19.7 - Easy difficulty uses success colour', (tester) async {
      await pumpRecipeCard(tester);

      final text = tester.widget<Text>(find.text('Easy'));

      expect(text.style?.color, AppColors.success);
    });

    testWidgets('WT19.8 - Medium difficulty uses amber colour', (tester) async {
      await pumpRecipeCard(tester, recipe: createRecipe(difficulty: 'Medium'));

      final text = tester.widget<Text>(find.text('Medium'));

      expect(text.style?.color, const Color(0xFF946200));
    });

    testWidgets('WT19.9 - Hard difficulty uses error colour', (tester) async {
      await pumpRecipeCard(tester, recipe: createRecipe(difficulty: 'Hard'));

      final text = tester.widget<Text>(find.text('Hard'));

      expect(text.style?.color, AppColors.error);
    });

    testWidgets('WT19.10 - Unknown difficulty uses fallback colour', (
      tester,
    ) async {
      await pumpRecipeCard(tester, recipe: createRecipe(difficulty: 'Unknown'));

      final text = tester.widget<Text>(find.text('Unknown'));

      expect(text.style?.color, AppColors.textSecondary);
    });
  });

  group('Personal Recipe Card - Image Handling', () {
    testWidgets('WT19.11 - Empty image path displays placeholder', (
      tester,
    ) async {
      await pumpRecipeCard(tester);

      expect(find.byType(Image), findsNothing);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              widget.icon == Icons.restaurant_menu &&
              widget.size == 36,
        ),
        findsOneWidget,
      );
    });

    testWidgets('WT19.12 - Whitespace image path displays placeholder', (
      tester,
    ) async {
      await pumpRecipeCard(tester, recipe: createRecipe(imagePath: '   '));

      expect(find.byType(Image), findsNothing);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              widget.icon == Icons.restaurant_menu &&
              widget.size == 36,
        ),
        findsOneWidget,
      );
    });

    testWidgets('WT19.13 - Valid asset image is displayed', (tester) async {
      await pumpRecipeCard(
        tester,
        recipe: createRecipe(
          imagePath: 'assets/images/branding/smart_cook_logo.png',
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.14 - Invalid asset image displays fallback', (
      tester,
    ) async {
      await pumpRecipeCard(
        tester,
        recipe: createRecipe(imagePath: 'assets/images/nonexistent_recipe.png'),
      );

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              widget.icon == Icons.restaurant_menu &&
              widget.size == 36,
        ),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('Personal Recipe Card - Action Buttons', () {
    testWidgets('WT19.15 - View button is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('View'), findsOneWidget);
    });

    testWidgets('WT19.16 - Edit button is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('WT19.17 - Delete button is displayed', (tester) async {
      await pumpRecipeCard(tester);

      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('WT19.18 - View callback is executed', (tester) async {
      int calls = 0;

      await pumpRecipeCard(
        tester,
        onView: () {
          calls++;
        },
      );

      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();

      expect(calls, 1);
    });

    testWidgets('WT19.19 - Edit callback is executed', (tester) async {
      int calls = 0;

      await pumpRecipeCard(
        tester,
        onEdit: () {
          calls++;
        },
      );

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(calls, 1);
    });

    testWidgets('WT19.20 - Delete callback is executed', (tester) async {
      int calls = 0;

      await pumpRecipeCard(
        tester,
        onDelete: () {
          calls++;
        },
      );

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(calls, 1);
    });

    testWidgets('WT19.21 - Action callbacks remain independent', (
      tester,
    ) async {
      int viewCalls = 0;
      int editCalls = 0;
      int deleteCalls = 0;

      await pumpRecipeCard(
        tester,
        onView: () {
          viewCalls++;
        },
        onEdit: () {
          editCalls++;
        },
        onDelete: () {
          deleteCalls++;
        },
      );

      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();

      expect(viewCalls, 1);
      expect(editCalls, 0);
      expect(deleteCalls, 0);

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(viewCalls, 1);
      expect(editCalls, 1);
      expect(deleteCalls, 0);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(viewCalls, 1);
      expect(editCalls, 1);
      expect(deleteCalls, 1);
    });
  });

  group('Personal Recipe Card - Responsive Layout', () {
    testWidgets('WT19.22 - Normal width has no overflow', (tester) async {
      await pumpRecipeCard(tester, width: 400);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.23 - Small screen width has no overflow', (tester) async {
      await pumpRecipeCard(tester, width: 280);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.24 - Narrow layout has no overflow', (tester) async {
      await pumpRecipeCard(tester, width: 220);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.25 - Increased text scaling has no overflow', (
      tester,
    ) async {
      await pumpRecipeCard(tester, width: 320, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.26 - Large text scaling has no overflow', (tester) async {
      await pumpRecipeCard(tester, width: 320, textScale: 2);

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.27 - Long recipe name has no overflow', (tester) async {
      await pumpRecipeCard(
        tester,
        width: 280,
        recipe: createRecipe(
          name:
              'Homemade Vegetable and Chicken Fried Rice '
              'with Fresh Herbs and Spices',
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.28 - Long description has no overflow', (tester) async {
      await pumpRecipeCard(
        tester,
        width: 280,
        recipe: createRecipe(
          description:
              'A delicious homemade recipe prepared using '
              'fresh vegetables and simple ingredients '
              'available in the kitchen.',
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT19.29 - Recipe name supports text truncation', (
      tester,
    ) async {
      await pumpRecipeCard(tester);

      final text = tester.widget<Text>(find.text('Homemade Pancakes'));

      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
    });

    testWidgets('WT19.30 - Description supports text truncation', (
      tester,
    ) async {
      await pumpRecipeCard(tester);

      final text = tester.widget<Text>(
        find.text('Soft and fluffy breakfast pancakes.'),
      );

      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
    });
  });
}
