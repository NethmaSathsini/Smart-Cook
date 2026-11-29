import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/widgets/common/primary_button.dart';
import 'package:smart_cook/widgets/common/custom_text_field.dart';
import 'package:smart_cook/widgets/common/password_field.dart';
import 'package:smart_cook/widgets/common/loading_indicator.dart';
import 'package:smart_cook/widgets/common/empty_state.dart';
import 'package:smart_cook/widgets/common/error_state.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';
import 'package:smart_cook/widgets/ingredient/ingredient_match_widget.dart';
import 'package:smart_cook/widgets/recipe/serving_size_selector.dart';

Widget buildTestApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  group('Primary Button Tests', () {
    testWidgets('WT01.1 - Executes callback when tapped', (tester) async {
      var pressed = false;

      await tester.pumpWidget(
        buildTestApp(
          PrimaryButton(text: 'Continue', onPressed: () => pressed = true),
        ),
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(pressed, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT01.2 - Disables button during loading', (tester) async {
      var pressed = false;

      await tester.pumpWidget(
        buildTestApp(
          PrimaryButton(
            text: 'Continue',
            isLoading: true,
            onPressed: () => pressed = true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

      expect(button.onPressed, isNull);
      expect(pressed, isFalse);
    });
  });

  group('Custom Text Field Tests', () {
    testWidgets('WT02.1 - Accepts user input', (tester) async {
      var enteredValue = '';

      await tester.pumpWidget(
        buildTestApp(
          CustomTextField(
            label: 'Full Name',
            onChanged: (value) => enteredValue = value,
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Test User');

      await tester.pump();

      expect(enteredValue, 'Test User');
      expect(find.text('Test User'), findsOneWidget);
    });

    testWidgets('WT02.2 - Displays validation error', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        buildTestApp(
          Form(
            key: formKey,
            child: CustomTextField(
              label: 'Full Name',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Full name is required';
                }

                return null;
              },
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pump();

      expect(find.text('Full name is required'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Test User');

      expect(formKey.currentState!.validate(), isTrue);

      await tester.pump();

      expect(find.text('Full name is required'), findsNothing);
    });
  });

  group('Password Field Tests', () {
    testWidgets('WT03.1 - Hides password by default', (tester) async {
      await tester.pumpWidget(buildTestApp(const PasswordField()));

      final field = tester.widget<EditableText>(find.byType(EditableText));

      expect(field.obscureText, isTrue);
      expect(find.byTooltip('Show password'), findsOneWidget);
    });

    testWidgets('WT03.2 - Toggles password visibility', (tester) async {
      await tester.pumpWidget(buildTestApp(const PasswordField()));

      await tester.enterText(find.byType(TextFormField), 'TestPassword123');

      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isFalse,
      );

      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue,
      );

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'TestPassword123',
      );
    });
  });

  group('Loading Indicator Tests', () {
    testWidgets('WT04.1 - Displays loading indicator and message', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp(const LoadingIndicator()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.text('Loading...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT04.2 - Displays custom loading message', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const LoadingIndicator(message: 'Loading recipes...', size: 50),
        ),
      );

      expect(find.text('Loading recipes...'), findsOneWidget);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });

  group('Empty State Tests', () {
    testWidgets('WT05.1 - Displays empty state content', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const EmptyState(
            icon: Icons.restaurant_menu,
            title: 'No Recipes Found',
            description: 'Add a recipe to get started.',
          ),
        ),
      );

      expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);

      expect(find.text('No Recipes Found'), findsOneWidget);

      expect(find.text('Add a recipe to get started.'), findsOneWidget);

      expect(find.byType(PrimaryButton), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT05.2 - Executes action button callback', (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        buildTestApp(
          EmptyState(
            icon: Icons.restaurant_menu,
            title: 'No Recipes Found',
            description: 'Add your first recipe.',
            actionText: 'Add Recipe',
            onAction: () => actionTriggered = true,
          ),
        ),
      );

      expect(find.text('Add Recipe'), findsOneWidget);

      await tester.tap(find.text('Add Recipe'));
      await tester.pump();

      expect(actionTriggered, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('Error State Tests', () {
    testWidgets('WT06.1 - Displays error message', (tester) async {
      await tester.pumpWidget(
        buildTestApp(const ErrorState(message: 'Unable to load recipes.')),
      );

      expect(find.text('Something Went Wrong'), findsOneWidget);

      expect(find.text('Unable to load recipes.'), findsOneWidget);

      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      expect(find.byType(PrimaryButton), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT06.2 - Executes retry callback', (tester) async {
      var retryCount = 0;

      await tester.pumpWidget(
        buildTestApp(
          ErrorState(
            message: 'Unable to load recipes.',
            onRetry: () => retryCount++,
          ),
        ),
      );

      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      await tester.pump();

      expect(retryCount, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('Recipe Card Tests', () {
    testWidgets('WT07.1 - Displays recipe information', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RecipeCard(
            name: 'Vegetable Fried Rice',
            description: 'A quick homemade rice dish.',
            totalTime: 25,
            difficulty: 'Easy',
            servings: 2,
          ),
        ),
      );

      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('A quick homemade rice dish.'), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('2 servings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT07.2 - Executes recipe tap callback', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        buildTestApp(
          RecipeCard(
            name: 'Vegetable Fried Rice',
            description: 'A quick homemade rice dish.',
            totalTime: 25,
            difficulty: 'Easy',
            servings: 2,
            onTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('Vegetable Fried Rice'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('WT07.3 - Toggles favourite state', (tester) async {
      var isFavourite = false;

      await tester.pumpWidget(
        buildTestApp(
          StatefulBuilder(
            builder: (context, setState) {
              return RecipeCard(
                name: 'Vegetable Fried Rice',
                description: 'A quick homemade rice dish.',
                totalTime: 25,
                difficulty: 'Easy',
                servings: 2,
                isFavourite: isFavourite,
                onFavouritePressed: () {
                  setState(() {
                    isFavourite = !isFavourite;
                  });
                },
              );
            },
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      await tester.tap(find.byTooltip('Add to favourites'));
      await tester.pump();

      expect(isFavourite, isTrue);
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      await tester.tap(find.byTooltip('Remove from favourites'));
      await tester.pump();

      expect(isFavourite, isFalse);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('WT07.4 - Displays placeholder without image', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RecipeCard(
            name: 'Vegetable Fried Rice',
            description: 'A quick homemade rice dish.',
            totalTime: 25,
            difficulty: 'Easy',
            servings: 2,
          ),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              widget.icon == Icons.restaurant_menu &&
              widget.size == 56,
        ),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('Ingredient Match Widget Tests', () {
    testWidgets('WT08.1 - Displays 80 percent match', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const IngredientMatchWidget(
            matchedIngredients: ['Rice', 'Carrot', 'Egg', 'Onion'],
            missingIngredients: ['Soy Sauce'],
          ),
        ),
      );

      expect(find.text('80% Match'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(find.text('Available Ingredients (4)'), findsOneWidget);
      expect(find.text('Missing Ingredients (1)'), findsOneWidget);
      expect(find.text('Soy Sauce'), findsOneWidget);

      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(progress.value, closeTo(0.8, 0.0001));
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT08.2 - Displays 100 percent match', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const IngredientMatchWidget(
            matchedIngredients: ['Rice', 'Carrot', 'Egg'],
            missingIngredients: [],
          ),
        ),
      );

      expect(find.text('100% Match'), findsOneWidget);
      expect(find.text('Missing Ingredients (0)'), findsOneWidget);

      expect(
        find.text('All required ingredient types are available!'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT08.3 - Displays zero percent match', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const IngredientMatchWidget(
            matchedIngredients: [],
            missingIngredients: ['Rice', 'Carrot'],
          ),
        ),
      );

      expect(find.text('0% Match'), findsOneWidget);
      expect(find.text('Available Ingredients (0)'), findsOneWidget);
      expect(find.text('Missing Ingredients (2)'), findsOneWidget);
      expect(find.text('No matching ingredients.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT08.4 - Handles empty ingredient lists', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const IngredientMatchWidget(
            matchedIngredients: [],
            missingIngredients: [],
          ),
        ),
      );

      expect(find.text('0% Match'), findsOneWidget);

      expect(find.text('No required ingredients specified.'), findsOneWidget);

      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(progress.value, 0.0);
      expect(tester.takeException(), isNull);
    });
  });

  group('Serving Size Selector Tests', () {
    testWidgets('WT09.1 - Displays current serving size', (tester) async {
      await tester.pumpWidget(
        buildTestApp(ServingSizeSelector(servings: 2, onChanged: (_) {})),
      );

      expect(find.text('Serving Size'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT09.2 - Increases serving size', (tester) async {
      var servings = 2;

      await tester.pumpWidget(
        buildTestApp(
          StatefulBuilder(
            builder: (context, setState) {
              return ServingSizeSelector(
                servings: servings,
                onChanged: (value) {
                  setState(() {
                    servings = value;
                  });
                },
              );
            },
          ),
        ),
      );

      await tester.tap(find.byTooltip('Increase servings'));
      await tester.pump();

      expect(servings, 3);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('WT09.3 - Decreases serving size', (tester) async {
      var servings = 2;

      await tester.pumpWidget(
        buildTestApp(
          StatefulBuilder(
            builder: (context, setState) {
              return ServingSizeSelector(
                servings: servings,
                onChanged: (value) {
                  setState(() {
                    servings = value;
                  });
                },
              );
            },
          ),
        ),
      );

      await tester.tap(find.byTooltip('Decrease servings'));
      await tester.pump();

      expect(servings, 1);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('WT09.4 - Enforces minimum serving limit', (tester) async {
      await tester.pumpWidget(
        buildTestApp(ServingSizeSelector(servings: 1, onChanged: (_) {})),
      );

      final decreaseButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Decrease servings',
        ),
      );

      final increaseButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Increase servings',
        ),
      );

      expect(decreaseButton.onPressed, isNull);
      expect(increaseButton.onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT09.5 - Enforces maximum serving limit', (tester) async {
      await tester.pumpWidget(
        buildTestApp(ServingSizeSelector(servings: 12, onChanged: (_) {})),
      );

      final decreaseButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Decrease servings',
        ),
      );

      final increaseButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Increase servings',
        ),
      );

      expect(decreaseButton.onPressed, isNotNull);
      expect(increaseButton.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}
