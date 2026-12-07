import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/core/constants/recipe_constants.dart';
import 'package:smart_cook/models/ingredient_model.dart';

void main() {
  late IngredientsController controller;

  IngredientModel createIngredient({
    String id = 'ingredient_001',
    String name = 'Carrot',
    double quantity = 200,
    String unit = 'g',
  }) {
    return IngredientModel(
      id: id,
      name: name,
      normalizedName: IngredientModel.normalizeName(name),
      quantity: quantity,
      unit: unit,
    );
  }

  bool addCarrot() {
    return controller.addIngredient(
      id: 'ingredient_001',
      name: 'Carrot',
      quantity: 200,
      unit: 'g',
    );
  }

  void addSampleIngredients() {
    addCarrot();

    controller.addIngredient(
      id: 'ingredient_002',
      name: 'Milk',
      quantity: 500,
      unit: 'ml',
    );

    controller.addIngredient(
      id: 'ingredient_003',
      name: 'Red Onion',
      quantity: 2,
      unit: 'piece',
    );
  }

  setUp(() {
    controller = IngredientsController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('Initial state and constructor', () {
    test('UT06.1 - Starts with empty ingredient collection', () {
      expect(controller.ingredients, isEmpty);
      expect(controller.ingredientCount, 0);
      expect(controller.hasIngredients, isFalse);
    });

    test('UT06.2 - Starts with empty search state', () {
      expect(controller.searchQuery, isEmpty);
      expect(controller.hasActiveSearch, isFalse);
      expect(controller.resultCount, 0);
    });

    test('UT06.3 - Accepts valid initial ingredients', () {
      final initialized = IngredientsController(
        initialIngredients: [createIngredient()],
      );

      addTearDown(initialized.dispose);

      expect(initialized.ingredientCount, 1);
      expect(initialized.hasIngredients, isTrue);
    });

    test('UT06.4 - Rejects duplicate initial IDs', () {
      expect(
        () => IngredientsController(
          initialIngredients: [
            createIngredient(),
            createIngredient(name: 'Potato'),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('UT06.5 - Rejects duplicate initial names', () {
      expect(
        () => IngredientsController(
          initialIngredients: [
            createIngredient(),
            createIngredient(id: 'ingredient_002', name: 'CARROT'),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('UT06.6 - Rejects invalid initial quantity', () {
      expect(
        () => IngredientsController(
          initialIngredients: [createIngredient(quantity: 0)],
        ),
        throwsArgumentError,
      );
    });

    test('UT06.7 - Ingredient collection is unmodifiable', () {
      addCarrot();

      expect(() => controller.ingredients.clear(), throwsUnsupportedError);

      expect(controller.ingredientCount, 1);
    });
  });

  group('Add ingredient', () {
    test('UT06.8 - Adds valid ingredient', () {
      expect(addCarrot(), isTrue);
      expect(controller.ingredientCount, 1);
      expect(controller.ingredients.first.name, 'Carrot');
    });

    test('UT06.9 - Stores correct ingredient values', () {
      addCarrot();

      final ingredient = controller.ingredients.first;

      expect(ingredient.id, 'ingredient_001');
      expect(ingredient.name, 'Carrot');
      expect(ingredient.normalizedName, 'carrot');
      expect(ingredient.quantity, 200.0);
      expect(ingredient.unit, 'g');
    });

    test('UT06.10 - Initializes timestamps and version', () {
      addCarrot();

      final ingredient = controller.ingredients.first;

      expect(ingredient.createdAt, isNotNull);
      expect(ingredient.updatedAt, ingredient.createdAt);
      expect(ingredient.version, 1);
    });

    test('UT06.11 - Rejects duplicate ingredient ID', () {
      addCarrot();

      final result = controller.addIngredient(
        id: 'ingredient_001',
        name: 'Potato',
        quantity: 300,
        unit: 'g',
      );

      expect(result, isFalse);
      expect(controller.ingredientCount, 1);
    });

    test('UT06.12 - Rejects duplicate ingredient name', () {
      addCarrot();

      final result = controller.addIngredient(
        id: 'ingredient_002',
        name: 'Carrot',
        quantity: 300,
        unit: 'g',
      );

      expect(result, isFalse);
      expect(controller.ingredientCount, 1);
    });

    test('UT06.13 - Rejects normalized duplicate name', () {
      addCarrot();

      final result = controller.addIngredient(
        id: 'ingredient_002',
        name: '  CARROT  ',
        quantity: 300,
        unit: 'g',
      );

      expect(result, isFalse);
      expect(controller.ingredientCount, 1);
    });

    test('UT06.14 - Normalizes ingredient name spacing', () {
      final result = controller.addIngredient(
        id: 'ingredient_001',
        name: '  Red   Onion  ',
        quantity: 2,
        unit: 'piece',
      );

      expect(result, isTrue);
      expect(controller.ingredients.first.name, 'Red Onion');
      expect(controller.ingredients.first.normalizedName, 'red onion');
    });

    test('UT06.15 - Rejects empty ingredient ID', () {
      final result = controller.addIngredient(
        id: ' ',
        name: 'Carrot',
        quantity: 200,
        unit: 'g',
      );

      expect(result, isFalse);
      expect(controller.ingredients, isEmpty);
    });

    test('UT06.16 - Rejects invalid ingredient data', () {
      expect(
        controller.addIngredient(
          id: 'ingredient_001',
          name: '',
          quantity: 200,
          unit: 'g',
        ),
        isFalse,
      );

      expect(
        controller.addIngredient(
          id: 'ingredient_002',
          name: 'Milk',
          quantity: -10,
          unit: 'ml',
        ),
        isFalse,
      );

      expect(
        controller.addIngredient(
          id: 'ingredient_003',
          name: 'Rice',
          quantity: 2,
          unit: 'invalid',
        ),
        isFalse,
      );

      expect(controller.ingredients, isEmpty);
    });

    test('UT06.17 - Accepts decimal quantity', () {
      final result = controller.addIngredient(
        id: 'ingredient_001',
        name: 'Rice',
        quantity: 1.5,
        unit: 'cup',
      );

      expect(result, isTrue);
      expect(controller.ingredients.first.quantity, 1.5);
    });
  });

  group('Update ingredient', () {
    test('UT06.18 - Updates existing ingredient', () {
      addCarrot();

      final result = controller.updateIngredient(
        id: 'ingredient_001',
        name: 'Fresh Carrot',
        quantity: 350,
        unit: 'g',
      );

      expect(result, isTrue);
      expect(controller.ingredients.first.name, 'Fresh Carrot');
      expect(controller.ingredients.first.quantity, 350.0);
      expect(controller.ingredientCount, 1);
    });

    test('UT06.19 - Preserves original ingredient ID', () {
      addCarrot();

      controller.updateIngredient(
        id: 'ingredient_001',
        name: 'Fresh Carrot',
        quantity: 350,
        unit: 'g',
      );

      expect(controller.ingredients.first.id, 'ingredient_001');
    });

    test('UT06.20 - Preserves original creation timestamp', () {
      addCarrot();

      final original = controller.ingredients.first;

      controller.updateIngredient(
        id: original.id,
        name: original.name,
        quantity: 350,
        unit: original.unit,
      );

      expect(controller.ingredients.first.createdAt, original.createdAt);
    });

    test('UT06.21 - Updates timestamp and increments version', () {
      addCarrot();

      final original = controller.ingredients.first;

      controller.updateIngredient(
        id: original.id,
        name: original.name,
        quantity: 350,
        unit: original.unit,
      );

      final updated = controller.ingredients.first;

      expect(updated.version, original.version + 1);
      expect(updated.updatedAt, isNotNull);
      expect(updated.updatedAt!.isBefore(original.updatedAt!), isFalse);
    });

    test('UT06.22 - Allows original name during update', () {
      addCarrot();

      final result = controller.updateIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 400,
        unit: 'g',
      );

      expect(result, isTrue);
      expect(controller.ingredients.first.quantity, 400.0);
    });

    test('UT06.23 - Rejects duplicate name during update', () {
      addSampleIngredients();

      final result = controller.updateIngredient(
        id: 'ingredient_001',
        name: 'MILK',
        quantity: 200,
        unit: 'g',
      );

      expect(result, isFalse);
      expect(controller.getIngredientById('ingredient_001')!.name, 'Carrot');
    });

    test('UT06.24 - Rejects unknown ingredient ID', () {
      addCarrot();

      final result = controller.updateIngredient(
        id: 'unknown',
        name: 'Potato',
        quantity: 300,
        unit: 'g',
      );

      expect(result, isFalse);
      expect(controller.ingredientCount, 1);
    });

    test('UT06.25 - Rejects invalid update without data changes', () {
      addCarrot();

      final original = controller.ingredients.first;

      final result = controller.updateIngredient(
        id: original.id,
        name: '',
        quantity: 0,
        unit: 'invalid',
      );

      expect(result, isFalse);
      expect(controller.ingredients.first.toMap(), original.toMap());
    });

    test('UT06.26 - Updates normalized name and unit', () {
      addCarrot();

      final result = controller.updateIngredient(
        id: 'ingredient_001',
        name: '  FRESH   Carrot  ',
        quantity: 0.35,
        unit: 'kg',
      );

      final ingredient = controller.ingredients.first;

      expect(result, isTrue);
      expect(ingredient.name, 'FRESH Carrot');
      expect(ingredient.normalizedName, 'fresh carrot');
      expect(ingredient.quantity, 0.35);
      expect(ingredient.unit, 'kg');
    });
  });

  group('Delete ingredient', () {
    test('UT06.27 - Deletes existing ingredient', () {
      addSampleIngredients();

      expect(controller.deleteIngredient('ingredient_001'), isTrue);

      expect(controller.ingredientCount, 2);
      expect(controller.getIngredientById('ingredient_001'), isNull);
    });

    test('UT06.28 - Rejects unknown ingredient deletion', () {
      addCarrot();

      expect(controller.deleteIngredient('unknown'), isFalse);

      expect(controller.ingredientCount, 1);
    });

    test('UT06.29 - Preserves other ingredients after deletion', () {
      addSampleIngredients();

      controller.deleteIngredient('ingredient_001');

      expect(
        controller.ingredients.map((item) => item.name),
        orderedEquals(['Milk', 'Red Onion']),
      );
    });

    test('UT06.30 - Returns empty state after final deletion', () {
      addCarrot();

      controller.deleteIngredient('ingredient_001');

      expect(controller.ingredients, isEmpty);
      expect(controller.ingredientCount, 0);
      expect(controller.hasIngredients, isFalse);
    });
  });

  group('Search functionality', () {
    test('UT06.31 - Returns all ingredients without search', () {
      addSampleIngredients();

      expect(controller.filteredIngredients.length, 3);
      expect(controller.resultCount, 3);
    });

    test('UT06.32 - Searches by full ingredient name', () {
      addSampleIngredients();

      controller.updateSearchQuery('Carrot');

      expect(controller.resultCount, 1);
      expect(controller.filteredIngredients.first.name, 'Carrot');
    });

    test('UT06.33 - Searches by partial ingredient name', () {
      addSampleIngredients();

      controller.updateSearchQuery('Onion');

      expect(controller.resultCount, 1);
      expect(controller.filteredIngredients.first.name, 'Red Onion');
    });

    test('UT06.34 - Supports case-insensitive search', () {
      addSampleIngredients();

      controller.updateSearchQuery('MILK');

      expect(controller.resultCount, 1);
      expect(controller.filteredIngredients.first.name, 'Milk');
    });

    test('UT06.35 - Normalizes search whitespace', () {
      addSampleIngredients();

      controller.updateSearchQuery('  Red   Onion  ');

      expect(controller.resultCount, 1);
      expect(controller.filteredIngredients.first.name, 'Red Onion');
    });

    test('UT06.36 - Returns empty results for unknown name', () {
      addSampleIngredients();

      controller.updateSearchQuery('Banana');

      expect(controller.filteredIngredients, isEmpty);
      expect(controller.resultCount, 0);
      expect(controller.ingredientCount, 3);
      expect(controller.hasActiveSearch, isTrue);
    });

    test('UT06.37 - Clears search and restores results', () {
      addSampleIngredients();

      controller.updateSearchQuery('Milk');
      controller.clearSearch();

      expect(controller.searchQuery, isEmpty);
      expect(controller.hasActiveSearch, isFalse);
      expect(controller.resultCount, 3);
    });

    test('UT06.38 - Filtered collection is unmodifiable', () {
      addSampleIngredients();

      controller.updateSearchQuery('Milk');

      expect(
        () => controller.filteredIngredients.clear(),
        throwsUnsupportedError,
      );

      expect(controller.resultCount, 1);
    });
  });

  group('Input validation', () {
    test('UT06.39 - Validates required ingredient name', () {
      expect(controller.validateName(null), isNotNull);
      expect(controller.validateName(''), isNotNull);
      expect(controller.validateName('   '), isNotNull);
      expect(controller.validateName('Carrot'), isNull);
    });

    test('UT06.40 - Validates maximum ingredient name length', () {
      final validName = List.filled(100, 'a').join();
      final invalidName = List.filled(101, 'a').join();

      expect(controller.validateName(validName), isNull);
      expect(controller.validateName(invalidName), isNotNull);
    });

    test('UT06.41 - Detects duplicate normalized names', () {
      addSampleIngredients();

      expect(controller.isDuplicateName('CARROT'), isTrue);
      expect(controller.isDuplicateName('  milk  '), isTrue);
      expect(controller.isDuplicateName('Red   Onion'), isTrue);
      expect(controller.isDuplicateName('Potato'), isFalse);
    });

    test('UT06.42 - Excludes current ingredient from validation', () {
      addCarrot();

      expect(
        controller.validateName('Carrot', excludeId: 'ingredient_001'),
        isNull,
      );

      expect(controller.validateName('Carrot'), isNotNull);
    });

    test('UT06.43 - Accepts valid positive quantities', () {
      for (final value in ['1', '200', '1.5', '0.001', ' 2 ']) {
        expect(
          controller.validateQuantity(value),
          isNull,
          reason: 'Expected valid quantity: $value',
        );
      }
    });

    test('UT06.44 - Rejects invalid quantities', () {
      for (final value in <String?>[
        null,
        '',
        ' ',
        '0',
        '-1',
        'abc',
        'NaN',
        'Infinity',
        '-Infinity',
      ]) {
        expect(
          controller.validateQuantity(value),
          isNotNull,
          reason: 'Expected invalid quantity: $value',
        );
      }
    });

    test('UT06.45 - Accepts all supported measurement units', () {
      for (final unit in RecipeConstants.units) {
        expect(controller.validateUnit(unit), isNull);
      }
    });

    test('UT06.46 - Rejects invalid measurement units', () {
      expect(controller.validateUnit(null), isNotNull);
      expect(controller.validateUnit(''), isNotNull);
      expect(controller.validateUnit('invalid'), isNotNull);
    });
  });

  group('Recommendation data and state management', () {
    test('UT06.47 - Returns normalized available ingredient names', () {
      addSampleIngredients();

      expect(
        controller.availableIngredientNames,
        equals({'carrot', 'milk', 'red onion'}),
      );
    });

    test('UT06.48 - Recommendation data is independent of search', () {
      addSampleIngredients();

      controller.updateSearchQuery('Milk');

      expect(controller.resultCount, 1);
      expect(
        controller.availableIngredientNames,
        equals({'carrot', 'milk', 'red onion'}),
      );
    });

    test('UT06.49 - Recommendation names update after CRUD', () {
      addSampleIngredients();

      controller.updateIngredient(
        id: 'ingredient_001',
        name: 'Fresh Carrot',
        quantity: 350,
        unit: 'g',
      );

      controller.deleteIngredient('ingredient_002');

      expect(
        controller.availableIngredientNames,
        equals({'fresh carrot', 'red onion'}),
      );
    });

    test('UT06.50 - Available ingredient names are unmodifiable', () {
      addCarrot();

      expect(
        () => controller.availableIngredientNames.add('potato'),
        throwsUnsupportedError,
      );
    });

    test('UT06.51 - Notifies listeners after successful changes', () {
      var notificationCount = 0;

      controller.addListener(() {
        notificationCount++;
      });

      addCarrot();
      expect(notificationCount, 1);

      controller.updateIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 350,
        unit: 'g',
      );
      expect(notificationCount, 2);

      controller.updateSearchQuery('Carrot');
      expect(notificationCount, 3);

      controller.clearSearch();
      expect(notificationCount, 4);

      controller.deleteIngredient('ingredient_001');
      expect(notificationCount, 5);
    });

    test('UT06.52 - Does not notify for rejected or unchanged actions', () {
      addCarrot();

      var notificationCount = 0;

      controller.addListener(() {
        notificationCount++;
      });

      addCarrot();

      controller.updateIngredient(
        id: 'unknown',
        name: 'Potato',
        quantity: 300,
        unit: 'g',
      );

      controller.deleteIngredient('unknown');
      controller.updateSearchQuery('');
      controller.clearSearch();

      expect(notificationCount, 0);
    });
  });
}
