import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/recipe_form_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/views/recipes/add_edit_recipe_screen.dart';
import 'package:smart_cook/widgets/recipe/ingredient_input_card.dart';
import 'package:smart_cook/widgets/recipe/instruction_input_card.dart';
import 'package:smart_cook/widgets/recipe/serving_size_selector.dart';

class RecipeResult {
  RecipeModel? recipe;
  bool completed = false;
}

RecipeModel createSampleRecipe() {
  return RecipeModel(
    id: 'personal_001',
    name: 'Homemade Pancakes',
    description: 'Soft homemade pancakes.',
    category: 'Breakfast',
    difficulty: 'Easy',
    prepTime: 10,
    cookTime: 15,
    servings: 2,
    imagePath: '',
    source: 'personal',
    ownerId: 'test_user',
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
    version: 1,
    ingredients: const [
      RecipeIngredientModel(
        name: 'Flour',
        normalizedName: 'flour',
        quantity: 200,
        unit: 'g',
      ),
    ],
    instructions: const ['Mix the ingredients.'],
  );
}

Future<RecipeResult> openRecipeForm(
  WidgetTester tester, {
  RecipeModel? recipe,
  String? recipeId,
  String? ownerId,
  double textScale = 1,
}) async {
  final result = RecipeResult();

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return Center(
              child: ElevatedButton(
                onPressed: () async {
                  result.recipe = await Navigator.of(context).push<RecipeModel>(
                    MaterialPageRoute<RecipeModel>(
                      builder: (_) => AddEditRecipeScreen(
                        recipe: recipe,
                        recipeId: recipeId ?? recipe?.id ?? 'personal_001',
                        ownerId: ownerId ?? recipe?.ownerId ?? 'test_user',
                      ),
                    ),
                  );

                  result.completed = true;
                },
                child: const Text('Open Recipe Form'),
              ),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open Recipe Form'));
  await tester.pumpAndSettle();

  return result;
}

Finder fieldWithLabel(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
}

String fieldValue(WidgetTester tester, String label) {
  return tester.widget<TextField>(fieldWithLabel(label)).controller!.text;
}

RecipeFormController getController(WidgetTester tester) {
  final context = tester.element(find.byType(IngredientInputCard).first);

  return context.read<RecipeFormController>();
}

Future<void> enterField(WidgetTester tester, String label, String value) async {
  final field = fieldWithLabel(label);

  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> tapButton(WidgetTester tester, String label) async {
  final button = find.text(label);

  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> fillValidForm(WidgetTester tester) async {
  await enterField(tester, 'Recipe Name', 'Homemade Pancakes');

  await enterField(tester, 'Description', 'Soft homemade pancakes.');

  await enterField(tester, 'Prep Time (min)', '10');
  await enterField(tester, 'Cook Time (min)', '15');
  await enterField(tester, 'Ingredient Name', 'Flour');
  await enterField(tester, 'Quantity', '200');

  await enterField(tester, 'Cooking Instruction', 'Mix the ingredients.');
}

void main() {
  group('Add Recipe Screen Rendering', () {
    testWidgets('Add Recipe screen displays correct title', (tester) async {
      await openRecipeForm(tester);

      expect(find.text('Add Recipe'), findsOneWidget);
      expect(find.text('Create your own homemade recipe.'), findsOneWidget);
    });

    testWidgets('All required form sections are displayed', (tester) async {
      await openRecipeForm(tester);

      expect(find.text('Basic Information'), findsOneWidget);
      expect(find.text('Ingredients'), findsOneWidget);
      expect(find.text('Cooking Instructions'), findsOneWidget);
      expect(find.text('Save Recipe'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('New recipe form contains correct default values', (
      tester,
    ) async {
      await openRecipeForm(tester);

      final controller = getController(tester);

      expect(controller.isEditMode, isFalse);
      expect(controller.category, 'Breakfast');
      expect(controller.difficulty, 'Easy');
      expect(controller.servings, 2);
      expect(controller.ingredients.length, 1);
      expect(controller.instructions.length, 1);
      expect(fieldValue(tester, 'Recipe Name'), isEmpty);
      expect(fieldValue(tester, 'Description'), isEmpty);
      expect(controller.hasUnsavedChanges, isFalse);
    });
  });

  group('Edit Recipe Screen Rendering', () {
    testWidgets('Edit Recipe screen displays correct title', (tester) async {
      await openRecipeForm(tester, recipe: createSampleRecipe());

      expect(find.text('Edit Recipe'), findsOneWidget);
      expect(find.text('Update your homemade recipe.'), findsOneWidget);

      expect(find.text('Update Recipe'), findsOneWidget);
      expect(find.text('Save Recipe'), findsNothing);
    });

    testWidgets('Existing basic information is displayed', (tester) async {
      await openRecipeForm(tester, recipe: createSampleRecipe());

      expect(fieldValue(tester, 'Recipe Name'), 'Homemade Pancakes');

      expect(fieldValue(tester, 'Description'), 'Soft homemade pancakes.');

      expect(fieldValue(tester, 'Prep Time (min)'), '10');
      expect(fieldValue(tester, 'Cook Time (min)'), '15');

      final controller = getController(tester);

      expect(controller.category, 'Breakfast');
      expect(controller.difficulty, 'Easy');
      expect(controller.servings, 2);
    });

    testWidgets('Existing ingredients and instructions are displayed', (
      tester,
    ) async {
      await openRecipeForm(tester, recipe: createSampleRecipe());

      expect(fieldValue(tester, 'Ingredient Name'), 'Flour');
      expect(fieldValue(tester, 'Quantity'), '200.0');

      expect(fieldValue(tester, 'Cooking Instruction'), 'Mix the ingredients.');

      final controller = getController(tester);

      expect(controller.ingredients.first.unit, 'g');
      expect(controller.isFormValid, isTrue);
      expect(controller.hasUnsavedChanges, isFalse);
    });
  });

  group('Basic Information Handling', () {
    testWidgets('Basic text fields update controller values', (tester) async {
      await openRecipeForm(tester);

      await enterField(tester, 'Recipe Name', 'Vegetable Rice');

      await enterField(tester, 'Description', 'A simple rice recipe.');

      await enterField(tester, 'Prep Time (min)', '20');
      await enterField(tester, 'Cook Time (min)', '30');

      final controller = getController(tester);

      expect(controller.name, 'Vegetable Rice');
      expect(controller.description, 'A simple rice recipe.');
      expect(controller.prepTime, '20');
      expect(controller.cookTime, '30');
      expect(controller.hasUnsavedChanges, isTrue);
    });

    testWidgets('Category and difficulty selections update controller', (
      tester,
    ) async {
      await openRecipeForm(tester);

      final category = find.byKey(const ValueKey('category_Breakfast'));

      await tester.ensureVisible(category);
      await tester.tap(category);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lunch').last);
      await tester.pumpAndSettle();

      final difficulty = find.byKey(const ValueKey('difficulty_Easy'));

      await tester.ensureVisible(difficulty);
      await tester.tap(difficulty);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Medium').last);
      await tester.pumpAndSettle();

      final controller = getController(tester);

      expect(controller.category, 'Lunch');
      expect(controller.difficulty, 'Medium');
    });

    testWidgets('Serving size selector updates recipe form state', (
      tester,
    ) async {
      await openRecipeForm(tester);

      final selector = find.byType(ServingSizeSelector);

      await tester.ensureVisible(selector);

      final widget = tester.widget<ServingSizeSelector>(selector);

      expect(widget.servings, 2);

      widget.onChanged(4);
      await tester.pumpAndSettle();

      expect(getController(tester).servings, 4);

      expect(tester.widget<ServingSizeSelector>(selector).servings, 4);

      widget.onChanged(1);
      await tester.pumpAndSettle();

      expect(getController(tester).servings, 1);

      widget.onChanged(12);
      await tester.pumpAndSettle();

      expect(getController(tester).servings, 12);

      widget.onChanged(13);
      await tester.pumpAndSettle();

      expect(getController(tester).servings, 12);
    });
  });

  group('Dynamic Form Components', () {
    testWidgets('Ingredients can be added and removed', (tester) async {
      await openRecipeForm(tester);

      await tapButton(tester, 'Add Ingredient');

      expect(find.byType(IngredientInputCard), findsNWidgets(2));
      expect(getController(tester).ingredients.length, 2);

      final remove = find.descendant(
        of: find.byType(IngredientInputCard).last,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Remove ingredient',
        ),
      );

      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();

      expect(find.byType(IngredientInputCard), findsOneWidget);
      expect(getController(tester).ingredients.length, 1);
    });

    testWidgets('Cooking instructions can be added and removed', (
      tester,
    ) async {
      await openRecipeForm(tester);

      await tapButton(tester, 'Add Step');

      expect(find.byType(InstructionInputCard), findsNWidgets(2));
      expect(getController(tester).instructions.length, 2);

      final remove = find.descendant(
        of: find.byType(InstructionInputCard).last,
        matching: find.byWidgetPredicate(
          (widget) => widget is IconButton && widget.tooltip == 'Remove step',
        ),
      );

      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();

      expect(find.byType(InstructionInputCard), findsOneWidget);
      expect(getController(tester).instructions.length, 1);
    });
  });

  group('Form Validation', () {
    testWidgets('Empty form cannot be submitted', (tester) async {
      final result = await openRecipeForm(tester);

      await tapButton(tester, 'Save Recipe');

      expect(find.byType(AddEditRecipeScreen), findsOneWidget);

      expect(
        find.text('Please complete all required fields correctly.'),
        findsOneWidget,
      );

      expect(find.text('Please enter a recipe name.'), findsOneWidget);

      expect(find.text('Please enter a description.'), findsOneWidget);

      expect(result.completed, isFalse);
      expect(result.recipe, isNull);
    });

    testWidgets('Invalid preparation time prevents submission', (tester) async {
      final result = await openRecipeForm(tester);

      await fillValidForm(tester);
      await enterField(tester, 'Prep Time (min)', '-5');

      await tapButton(tester, 'Save Recipe');

      expect(find.text('Enter a non-negative whole number.'), findsOneWidget);

      expect(result.completed, isFalse);
      expect(result.recipe, isNull);
    });

    testWidgets('Invalid ingredient quantity prevents submission', (
      tester,
    ) async {
      final result = await openRecipeForm(tester);

      await fillValidForm(tester);
      await enterField(tester, 'Quantity', '0');

      await tapButton(tester, 'Save Recipe');

      expect(
        find.text('Enter a valid quantity greater than zero.'),
        findsOneWidget,
      );

      expect(result.completed, isFalse);
      expect(result.recipe, isNull);
    });
  });

  group('Save and Update Functionality', () {
    testWidgets('Valid new recipe is returned to previous screen', (
      tester,
    ) async {
      final result = await openRecipeForm(tester);

      await fillValidForm(tester);
      await tapButton(tester, 'Save Recipe');

      expect(find.byType(AddEditRecipeScreen), findsNothing);
      expect(find.text('Open Recipe Form'), findsOneWidget);
      expect(result.completed, isTrue);
      expect(result.recipe, isNotNull);

      final recipe = result.recipe!;

      expect(recipe.id, 'personal_001');
      expect(recipe.ownerId, 'test_user');
      expect(recipe.source, 'personal');
      expect(recipe.name, 'Homemade Pancakes');
      expect(recipe.description, 'Soft homemade pancakes.');
      expect(recipe.prepTime, 10);
      expect(recipe.cookTime, 15);
      expect(recipe.servings, 2);
      expect(recipe.version, 1);
      expect(recipe.ingredients.first.name, 'Flour');
      expect(recipe.ingredients.first.quantity, 200.0);
      expect(recipe.instructions.first, 'Mix the ingredients.');
    });

    testWidgets('Updating a recipe preserves identity and version history', (
      tester,
    ) async {
      final original = createSampleRecipe();

      final result = await openRecipeForm(tester, recipe: original);

      await enterField(tester, 'Recipe Name', 'Banana Pancakes');
      await enterField(tester, 'Quantity', '250');

      await tapButton(tester, 'Update Recipe');

      expect(result.completed, isTrue);
      expect(result.recipe, isNotNull);
      expect(find.byType(AddEditRecipeScreen), findsNothing);

      final updated = result.recipe!;

      expect(updated.name, 'Banana Pancakes');
      expect(updated.ingredients.first.quantity, 250.0);
      expect(updated.id, original.id);
      expect(updated.ownerId, original.ownerId);
      expect(updated.createdAt, original.createdAt);
      expect(updated.version, 2);
      expect(original.name, 'Homemade Pancakes');
      expect(original.ingredients.first.quantity, 200.0);
    });

    testWidgets('Invalid owner ID prevents recipe preparation', (tester) async {
      final result = await openRecipeForm(tester, ownerId: '');

      await fillValidForm(tester);
      await tapButton(tester, 'Save Recipe');

      expect(
        find.text('Unable to prepare the recipe. Please try again.'),
        findsOneWidget,
      );

      expect(find.byType(AddEditRecipeScreen), findsOneWidget);
      expect(result.completed, isFalse);
      expect(result.recipe, isNull);
    });
  });

  group('Cancel and Navigation Handling', () {
    testWidgets('Unchanged form closes without confirmation', (tester) async {
      final result = await openRecipeForm(tester);

      await tapButton(tester, 'Cancel');

      expect(find.text('Discard Changes?'), findsNothing);
      expect(find.byType(AddEditRecipeScreen), findsNothing);
      expect(result.completed, isTrue);
      expect(result.recipe, isNull);
    });

    testWidgets('Changed form displays discard confirmation', (tester) async {
      final result = await openRecipeForm(tester);

      await enterField(tester, 'Recipe Name', 'New Recipe');
      await tapButton(tester, 'Cancel');

      expect(find.text('Discard Changes?'), findsOneWidget);
      expect(find.text('Keep Editing'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
      expect(result.completed, isFalse);
    });

    testWidgets('Keep Editing preserves entered values', (tester) async {
      final result = await openRecipeForm(tester);

      await enterField(tester, 'Recipe Name', 'New Recipe');
      await tapButton(tester, 'Cancel');

      await tester.tap(find.text('Keep Editing'));
      await tester.pumpAndSettle();

      expect(find.text('Discard Changes?'), findsNothing);
      expect(find.byType(AddEditRecipeScreen), findsOneWidget);
      expect(fieldValue(tester, 'Recipe Name'), 'New Recipe');
      expect(result.completed, isFalse);
    });

    testWidgets('Discard closes form without returning a recipe', (
      tester,
    ) async {
      final result = await openRecipeForm(tester);

      await enterField(tester, 'Recipe Name', 'New Recipe');
      await tapButton(tester, 'Cancel');

      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditRecipeScreen), findsNothing);
      expect(find.text('Open Recipe Form'), findsOneWidget);
      expect(result.completed, isTrue);
      expect(result.recipe, isNull);
    });

    testWidgets('Back navigation protects unsaved recipe changes', (
      tester,
    ) async {
      final result = await openRecipeForm(tester);

      await enterField(tester, 'Recipe Name', 'New Recipe');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Discard Changes?'), findsOneWidget);

      await tester.tap(find.text('Keep Editing'));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditRecipeScreen), findsOneWidget);
      expect(fieldValue(tester, 'Recipe Name'), 'New Recipe');
      expect(result.completed, isFalse);
    });
  });

  group('Responsive Layout', () {
    testWidgets('Recipe form supports narrow mobile screens', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await openRecipeForm(tester);

      expect(find.text('Add Recipe'), findsOneWidget);

      await tester.ensureVisible(find.text('Save Recipe'));
      await tester.pumpAndSettle();

      expect(find.text('Save Recipe'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Recipe form supports larger text sizes', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 720));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await openRecipeForm(tester, textScale: 1.5);

      expect(find.text('Add Recipe'), findsOneWidget);

      await tester.ensureVisible(find.text('Save Recipe'));
      await tester.pumpAndSettle();

      expect(find.text('Save Recipe'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
