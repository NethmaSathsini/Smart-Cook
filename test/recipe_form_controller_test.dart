import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/recipe_form_controller.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';

void fillValidForm(RecipeFormController controller) {
  controller.updateName('Homemade Pancakes');
  controller.updateDescription('Soft homemade pancakes.');
  controller.updateCategory('Breakfast');
  controller.updateDifficulty('Easy');
  controller.updatePrepTime('10');
  controller.updateCookTime('15');
  controller.updateServings(2);

  controller.updateIngredient(
    controller.ingredients.first.id,
    name: 'Flour',
    quantity: '200',
    unit: 'g',
  );

  controller.updateInstruction(
    controller.instructions.first.id,
    'Mix the ingredients.',
  );
}

RecipeModel createSampleRecipe({String source = 'personal'}) {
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
    source: source,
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

void main() {
  late RecipeFormController controller;

  setUp(() {
    controller = RecipeFormController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('Initial Controller State', () {
    test('Initial form values are correct', () {
      expect(controller.isEditMode, isFalse);
      expect(controller.name, isEmpty);
      expect(controller.description, isEmpty);
      expect(controller.category, 'Breakfast');
      expect(controller.difficulty, 'Easy');
      expect(controller.prepTime, isEmpty);
      expect(controller.cookTime, isEmpty);
      expect(controller.servings, 2);
    });

    test('Initial ingredient and instruction rows are available', () {
      expect(controller.ingredients.length, 1);
      expect(controller.instructions.length, 1);
      expect(controller.canRemoveIngredient, isFalse);
      expect(controller.canRemoveInstruction, isFalse);
    });

    test('Initial form is invalid and has no unsaved changes', () {
      expect(controller.isFormValid, isFalse);
      expect(controller.hasUnsavedChanges, isFalse);
    });
  });

  group('Basic Information Updates', () {
    test('Recipe name and description can be updated', () {
      controller.updateName('Vegetable Rice');
      controller.updateDescription('A simple rice recipe.');

      expect(controller.name, 'Vegetable Rice');
      expect(controller.description, 'A simple rice recipe.');
    });

    test('Valid category and difficulty can be updated', () {
      controller.updateCategory('Lunch');
      controller.updateDifficulty('Medium');

      expect(controller.category, 'Lunch');
      expect(controller.difficulty, 'Medium');
    });

    test('Invalid category and difficulty are rejected', () {
      controller.updateCategory('Invalid Category');
      controller.updateDifficulty('Invalid Difficulty');

      expect(controller.category, 'Breakfast');
      expect(controller.difficulty, 'Easy');
      expect(controller.hasUnsavedChanges, isFalse);
    });

    test('Preparation and cooking times can be updated', () {
      controller.updatePrepTime('20');
      controller.updateCookTime('30');

      expect(controller.prepTime, '20');
      expect(controller.cookTime, '30');
    });
  });

  group('Input Validation', () {
    test('Recipe name validation handles empty and long values', () {
      expect(controller.validateName(null), isNotNull);
      expect(controller.validateName(''), isNotNull);
      expect(controller.validateName('   '), isNotNull);
      expect(controller.validateName(List.filled(100, 'a').join()), isNull);
      expect(controller.validateName(List.filled(101, 'a').join()), isNotNull);
      expect(controller.validateName('Pancakes'), isNull);
    });

    test('Description validation handles empty and long values', () {
      expect(controller.validateDescription(null), isNotNull);
      expect(controller.validateDescription(''), isNotNull);
      expect(controller.validateDescription('   '), isNotNull);
      expect(
        controller.validateDescription(List.filled(500, 'a').join()),
        isNull,
      );
      expect(
        controller.validateDescription(List.filled(501, 'a').join()),
        isNotNull,
      );
      expect(controller.validateDescription('Simple recipe'), isNull);
    });

    test('Category validation accepts supported categories', () {
      expect(controller.validateCategory('Breakfast'), isNull);
      expect(controller.validateCategory('Lunch'), isNull);
      expect(controller.validateCategory('Invalid'), isNotNull);
      expect(controller.validateCategory(null), isNotNull);
    });

    test('Difficulty validation accepts supported difficulties', () {
      expect(controller.validateDifficulty('Easy'), isNull);
      expect(controller.validateDifficulty('Medium'), isNull);
      expect(controller.validateDifficulty('Hard'), isNull);
      expect(controller.validateDifficulty('Invalid'), isNotNull);
      expect(controller.validateDifficulty(null), isNotNull);
    });

    test('Time validation accepts non-negative whole numbers', () {
      expect(controller.validateTime('0'), isNull);
      expect(controller.validateTime('15'), isNull);
      expect(controller.validateTime(' 20 '), isNull);
      expect(controller.validateTime('-1'), isNotNull);
      expect(controller.validateTime('1.5'), isNotNull);
      expect(controller.validateTime('abc'), isNotNull);
      expect(controller.validateTime(''), isNotNull);
      expect(controller.validateTime(null), isNotNull);
    });

    test('Ingredient name validation rejects empty values', () {
      expect(controller.validateIngredientName(null), isNotNull);
      expect(controller.validateIngredientName(''), isNotNull);
      expect(controller.validateIngredientName('   '), isNotNull);
      expect(controller.validateIngredientName('Flour'), isNull);
    });

    test('Ingredient quantity validation rejects invalid numbers', () {
      expect(controller.validateIngredientQuantity('1'), isNull);
      expect(controller.validateIngredientQuantity('0.5'), isNull);
      expect(controller.validateIngredientQuantity(' 2.5 '), isNull);

      for (final value in [
        '',
        '0',
        '-1',
        'abc',
        'NaN',
        'Infinity',
        '-Infinity',
      ]) {
        expect(
          controller.validateIngredientQuantity(value),
          isNotNull,
          reason: 'Invalid quantity: $value',
        );
      }

      expect(controller.validateIngredientQuantity(null), isNotNull);
    });

    test('Ingredient unit validation accepts supported units', () {
      expect(controller.validateIngredientUnit('g'), isNull);
      expect(controller.validateIngredientUnit('cup'), isNull);
      expect(controller.validateIngredientUnit('piece'), isNull);
      expect(controller.validateIngredientUnit('Invalid'), isNotNull);
      expect(controller.validateIngredientUnit(null), isNotNull);
    });

    test('Cooking instruction validation rejects empty values', () {
      expect(controller.validateInstruction(null), isNotNull);
      expect(controller.validateInstruction(''), isNotNull);
      expect(controller.validateInstruction('   '), isNotNull);
      expect(controller.validateInstruction('Mix well.'), isNull);
    });
  });

  group('Serving Size Boundaries', () {
    test('Minimum serving size is accepted', () {
      controller.updateServings(1);
      expect(controller.servings, 1);
    });

    test('Maximum serving size is accepted', () {
      controller.updateServings(12);
      expect(controller.servings, 12);
    });

    test('Serving sizes outside the allowed range are rejected', () {
      controller.updateServings(0);
      expect(controller.servings, 2);

      controller.updateServings(13);
      expect(controller.servings, 2);

      controller.updateServings(-1);
      expect(controller.servings, 2);
    });
  });

  group('Dynamic Ingredient Management', () {
    test('New ingredient rows can be added', () {
      controller.addIngredient();

      expect(controller.ingredients.length, 2);
      expect(controller.canRemoveIngredient, isTrue);
      expect(
        controller.ingredients.first.id,
        isNot(controller.ingredients.last.id),
      );
    });

    test('Ingredient values can be updated', () {
      final id = controller.ingredients.first.id;

      controller.updateIngredient(
        id,
        name: 'Milk',
        quantity: '1.5',
        unit: 'cup',
      );

      final ingredient = controller.ingredients.first;

      expect(ingredient.name, 'Milk');
      expect(ingredient.quantity, '1.5');
      expect(ingredient.unit, 'cup');
    });

    test('Selected ingredient can be removed', () {
      final firstId = controller.ingredients.first.id;

      controller.addIngredient();
      final secondId = controller.ingredients.last.id;

      controller.removeIngredient(firstId);

      expect(controller.ingredients.length, 1);
      expect(controller.ingredients.first.id, secondId);
    });

    test('Last ingredient cannot be removed', () {
      controller.removeIngredient(controller.ingredients.first.id);

      expect(controller.ingredients.length, 1);
      expect(controller.canRemoveIngredient, isFalse);
    });

    test('Invalid ingredient operations are ignored', () {
      controller.addIngredient();
      final id = controller.ingredients.first.id;
      final originalUnit = controller.ingredients.first.unit;

      controller.updateIngredient(id, unit: 'Invalid');
      controller.updateIngredient(999, name: 'Unknown');
      controller.removeIngredient(999);

      expect(controller.ingredients.length, 2);
      expect(controller.ingredients.first.unit, originalUnit);
      expect(controller.ingredients.first.name, isEmpty);
    });
  });

  group('Dynamic Instruction Management', () {
    test('New instruction rows can be added', () {
      controller.addInstruction();

      expect(controller.instructions.length, 2);
      expect(controller.canRemoveInstruction, isTrue);
      expect(
        controller.instructions.first.id,
        isNot(controller.instructions.last.id),
      );
    });

    test('Instruction text can be updated', () {
      final id = controller.instructions.first.id;

      controller.updateInstruction(id, 'Mix the ingredients.');

      expect(controller.instructions.first.instruction, 'Mix the ingredients.');
    });

    test('Selected instruction can be removed', () {
      final firstId = controller.instructions.first.id;

      controller.addInstruction();
      final secondId = controller.instructions.last.id;

      controller.removeInstruction(firstId);

      expect(controller.instructions.length, 1);
      expect(controller.instructions.first.id, secondId);
    });

    test('Last instruction and unknown IDs are protected', () {
      controller.removeInstruction(controller.instructions.first.id);

      expect(controller.instructions.length, 1);

      controller.addInstruction();
      controller.removeInstruction(999);
      controller.updateInstruction(999, 'Unknown step');

      expect(controller.instructions.length, 2);
      expect(controller.instructions.first.instruction, isEmpty);
      expect(controller.instructions.last.instruction, isEmpty);
    });
  });

  group('Recipe Creation', () {
    test('Incomplete form cannot create a recipe', () {
      final recipe = controller.buildRecipe(
        recipeId: 'personal_001',
        ownerId: 'test_user',
      );

      expect(controller.isFormValid, isFalse);
      expect(recipe, isNull);
    });

    test('Valid form creates a personal recipe', () {
      fillValidForm(controller);

      expect(controller.isFormValid, isTrue);

      final recipe = controller.buildRecipe(
        recipeId: 'personal_001',
        ownerId: 'test_user',
      )!;

      expect(recipe.id, 'personal_001');
      expect(recipe.ownerId, 'test_user');
      expect(recipe.source, 'personal');
      expect(recipe.isPersonal, isTrue);
      expect(recipe.name, 'Homemade Pancakes');
      expect(recipe.description, 'Soft homemade pancakes.');
      expect(recipe.category, 'Breakfast');
      expect(recipe.difficulty, 'Easy');
      expect(recipe.prepTime, 10);
      expect(recipe.cookTime, 15);
      expect(recipe.totalTime, 25);
      expect(recipe.servings, 2);
      expect(recipe.version, 1);
      expect(recipe.createdAt, isNotNull);
      expect(recipe.updatedAt, isNotNull);
      expect(recipe.ingredients.length, 1);
      expect(recipe.ingredients.first.quantity, 200.0);
      expect(recipe.instructions.first, 'Mix the ingredients.');
    });

    test('Recipe text and ingredient names are normalized correctly', () {
      fillValidForm(controller);

      controller.updateName('  Homemade Pancakes  ');
      controller.updateDescription('  Soft pancakes.  ');

      controller.updateIngredient(
        controller.ingredients.first.id,
        name: '  Brown   Sugar  ',
        quantity: ' 2.5 ',
        unit: 'tbsp',
      );

      controller.updateInstruction(
        controller.instructions.first.id,
        '  Mix well.  ',
      );

      final recipe = controller.buildRecipe(
        recipeId: 'personal_001',
        ownerId: 'test_user',
      )!;

      expect(recipe.name, 'Homemade Pancakes');
      expect(recipe.description, 'Soft pancakes.');
      expect(recipe.ingredients.first.name, 'Brown   Sugar');
      expect(recipe.ingredients.first.normalizedName, 'brown sugar');
      expect(recipe.ingredients.first.quantity, 2.5);
      expect(recipe.instructions.first, 'Mix well.');
    });

    test('Invalid recipe and owner IDs are rejected', () {
      fillValidForm(controller);

      expect(
        controller.buildRecipe(recipeId: '', ownerId: 'test_user'),
        isNull,
      );

      expect(
        controller.buildRecipe(recipeId: 'personal_001', ownerId: ''),
        isNull,
      );

      expect(
        controller.buildRecipe(recipeId: '   ', ownerId: 'test_user'),
        isNull,
      );

      expect(
        controller.buildRecipe(recipeId: 'personal_001', ownerId: '   '),
        isNull,
      );
    });
  });

  group('Recipe Editing', () {
    test('Existing personal recipe initializes edit mode correctly', () {
      final original = createSampleRecipe();
      final editController = RecipeFormController(recipe: original);
      addTearDown(editController.dispose);

      expect(editController.isEditMode, isTrue);
      expect(editController.name, original.name);
      expect(editController.description, original.description);
      expect(editController.category, original.category);
      expect(editController.difficulty, original.difficulty);
      expect(editController.prepTime, '10');
      expect(editController.cookTime, '15');
      expect(editController.servings, 2);
      expect(editController.ingredients.first.name, 'Flour');
      expect(editController.ingredients.first.quantity, '200.0');
      expect(
        editController.instructions.first.instruction,
        'Mix the ingredients.',
      );
      expect(editController.hasUnsavedChanges, isFalse);
      expect(editController.isFormValid, isTrue);
    });

    test('Recipe update preserves identity and increments version', () {
      final original = createSampleRecipe();
      final editController = RecipeFormController(recipe: original);
      addTearDown(editController.dispose);

      editController.updateName('Banana Pancakes');
      editController.updateServings(3);

      final updated = editController.buildRecipe(
        recipeId: original.id,
        ownerId: original.ownerId!,
      )!;

      expect(updated.id, original.id);
      expect(updated.ownerId, original.ownerId);
      expect(updated.createdAt, original.createdAt);
      expect(updated.imagePath, original.imagePath);
      expect(updated.version, 2);
      expect(updated.name, 'Banana Pancakes');
      expect(updated.servings, 3);
      expect(updated.updatedAt, isNotNull);
      expect(original.name, 'Homemade Pancakes');
      expect(original.servings, 2);
      expect(original.version, 1);
    });

    test('Changing existing recipe identity or owner is rejected', () {
      final original = createSampleRecipe();
      final editController = RecipeFormController(recipe: original);
      addTearDown(editController.dispose);

      expect(
        editController.buildRecipe(
          recipeId: 'different_recipe',
          ownerId: original.ownerId!,
        ),
        isNull,
      );

      expect(
        editController.buildRecipe(
          recipeId: original.id,
          ownerId: 'different_user',
        ),
        isNull,
      );
    });

    test('Default recipes cannot be edited', () {
      final original = createSampleRecipe(source: 'default');

      expect(() => RecipeFormController(recipe: original), throwsArgumentError);
    });
  });

  group('State Management', () {
    test('Updating a field marks the form as changed', () {
      var notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateName('Pancakes');

      expect(controller.hasUnsavedChanges, isTrue);
      expect(notifications, 1);
    });

    test('Unchanged values do not trigger unnecessary notifications', () {
      var notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateName('');
      controller.updateCategory('Breakfast');
      controller.updateDifficulty('Easy');
      controller.updateServings(2);

      expect(notifications, 0);
      expect(controller.hasUnsavedChanges, isFalse);
    });

    test('Marking form as saved clears unsaved changes', () {
      var notifications = 0;

      controller.addListener(() {
        notifications++;
      });

      controller.updateName('Pancakes');
      expect(controller.hasUnsavedChanges, isTrue);

      controller.markAsSaved();
      expect(controller.hasUnsavedChanges, isFalse);
      expect(notifications, 2);

      controller.markAsSaved();
      expect(notifications, 2);
    });
  });
}
