import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/models/ingredient_model.dart';

void main() {
  final createdAt = DateTime(2026, 12, 7, 10);
  final updatedAt = DateTime(2026, 12, 7, 12);

  IngredientModel createIngredient() {
    return IngredientModel(
      id: 'ingredient_001',
      name: 'Carrot',
      normalizedName: 'carrot',
      quantity: 200,
      unit: 'g',
      createdAt: createdAt,
      updatedAt: updatedAt,
      version: 2,
    );
  }

  group('IngredientModel constructor', () {
    test('UT05.1 - Creates ingredient with correct values', () {
      final ingredient = createIngredient();

      expect(ingredient.id, 'ingredient_001');
      expect(ingredient.name, 'Carrot');
      expect(ingredient.normalizedName, 'carrot');
      expect(ingredient.quantity, 200.0);
      expect(ingredient.unit, 'g');
      expect(ingredient.createdAt, createdAt);
      expect(ingredient.updatedAt, updatedAt);
      expect(ingredient.version, 2);
    });

    test('UT05.2 - Uses default version', () {
      const ingredient = IngredientModel(
        id: 'ingredient_002',
        name: 'Egg',
        normalizedName: 'egg',
        quantity: 4,
        unit: 'piece',
      );

      expect(ingredient.version, 1);
    });

    test('UT05.3 - Allows optional timestamps', () {
      const ingredient = IngredientModel(
        id: 'ingredient_002',
        name: 'Egg',
        normalizedName: 'egg',
        quantity: 4,
        unit: 'piece',
      );

      expect(ingredient.createdAt, isNull);
      expect(ingredient.updatedAt, isNull);
    });

    test('UT05.4 - Preserves decimal quantity', () {
      const ingredient = IngredientModel(
        id: 'ingredient_003',
        name: 'Rice',
        normalizedName: 'rice',
        quantity: 1.5,
        unit: 'cup',
      );

      expect(ingredient.quantity, 1.5);
    });
  });

  group('IngredientModel fromMap', () {
    test('UT05.5 - Creates ingredient from complete map', () {
      final ingredient = IngredientModel.fromMap(
        id: 'ingredient_001',
        map: {
          'name': 'Carrot',
          'normalizedName': 'carrot',
          'quantity': 200.0,
          'unit': 'g',
          'createdAt': createdAt,
          'updatedAt': updatedAt,
          'version': 2,
        },
      );

      expect(ingredient.id, 'ingredient_001');
      expect(ingredient.name, 'Carrot');
      expect(ingredient.normalizedName, 'carrot');
      expect(ingredient.quantity, 200.0);
      expect(ingredient.unit, 'g');
      expect(ingredient.createdAt, createdAt);
      expect(ingredient.updatedAt, updatedAt);
      expect(ingredient.version, 2);
    });

    test('UT05.6 - Converts integer quantity to double', () {
      final ingredient = IngredientModel.fromMap(
        id: 'ingredient_002',
        map: {
          'name': 'Egg',
          'normalizedName': 'egg',
          'quantity': 4,
          'unit': 'piece',
        },
      );

      expect(ingredient.quantity, isA<double>());
      expect(ingredient.quantity, 4.0);
    });

    test('UT05.7 - Preserves decimal quantity from map', () {
      final ingredient = IngredientModel.fromMap(
        id: 'ingredient_003',
        map: {
          'name': 'Rice',
          'normalizedName': 'rice',
          'quantity': 1.5,
          'unit': 'cup',
        },
      );

      expect(ingredient.quantity, 1.5);
    });

    test('UT05.8 - Uses default version when missing', () {
      final ingredient = IngredientModel.fromMap(
        id: 'ingredient_004',
        map: {
          'name': 'Milk',
          'normalizedName': 'milk',
          'quantity': 500,
          'unit': 'ml',
        },
      );

      expect(ingredient.version, 1);
    });

    test('UT05.9 - Handles missing timestamps', () {
      final ingredient = IngredientModel.fromMap(
        id: 'ingredient_004',
        map: {
          'name': 'Milk',
          'normalizedName': 'milk',
          'quantity': 500,
          'unit': 'ml',
        },
      );

      expect(ingredient.createdAt, isNull);
      expect(ingredient.updatedAt, isNull);
    });
  });

  group('IngredientModel toMap', () {
    test('UT05.10 - Converts ingredient to correct map', () {
      final ingredient = createIngredient();

      expect(ingredient.toMap(), {
        'name': 'Carrot',
        'normalizedName': 'carrot',
        'quantity': 200.0,
        'unit': 'g',
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'version': 2,
      });
    });

    test('UT05.11 - Does not include document ID in map', () {
      final ingredient = createIngredient();

      expect(ingredient.toMap().containsKey('id'), isFalse);
    });

    test('UT05.12 - Preserves values after map conversion', () {
      final original = createIngredient();

      final restored = IngredientModel.fromMap(
        id: original.id,
        map: original.toMap(),
      );

      expect(restored.id, original.id);
      expect(restored.toMap(), original.toMap());
    });
  });

  group('IngredientModel copyWith', () {
    test('UT05.13 - Updates ingredient name', () {
      final ingredient = createIngredient();

      final updated = ingredient.copyWith(
        name: 'Fresh Carrot',
        normalizedName: 'fresh carrot',
      );

      expect(updated.name, 'Fresh Carrot');
      expect(updated.normalizedName, 'fresh carrot');
    });

    test('UT05.14 - Updates quantity', () {
      final ingredient = createIngredient();
      final updated = ingredient.copyWith(quantity: 350);

      expect(updated.quantity, 350.0);
    });

    test('UT05.15 - Updates measurement unit', () {
      final ingredient = createIngredient();

      final updated = ingredient.copyWith(quantity: 0.2, unit: 'kg');

      expect(updated.quantity, 0.2);
      expect(updated.unit, 'kg');
    });

    test('UT05.16 - Preserves original ingredient ID', () {
      final ingredient = createIngredient();
      final updated = ingredient.copyWith(quantity: 400);

      expect(updated.id, ingredient.id);
    });

    test('UT05.17 - Preserves original creation timestamp', () {
      final ingredient = createIngredient();
      final updated = ingredient.copyWith(quantity: 400);

      expect(updated.createdAt, createdAt);
    });

    test('UT05.18 - Updates modification timestamp', () {
      final ingredient = createIngredient();
      final newTimestamp = DateTime(2026, 12, 7, 15);

      final updated = ingredient.copyWith(updatedAt: newTimestamp);

      expect(updated.updatedAt, newTimestamp);
    });

    test('UT05.19 - Updates record version', () {
      final ingredient = createIngredient();
      final updated = ingredient.copyWith(version: 3);

      expect(updated.version, 3);
    });

    test('UT05.20 - Does not modify original ingredient', () {
      final ingredient = createIngredient();

      final updated = ingredient.copyWith(
        name: 'Fresh Carrot',
        normalizedName: 'fresh carrot',
        quantity: 350,
        version: 3,
      );

      expect(ingredient.name, 'Carrot');
      expect(ingredient.normalizedName, 'carrot');
      expect(ingredient.quantity, 200.0);
      expect(ingredient.version, 2);
      expect(identical(ingredient, updated), isFalse);
    });

    test('UT05.21 - Preserves values when no changes supplied', () {
      final ingredient = createIngredient();
      final copied = ingredient.copyWith();

      expect(copied.id, ingredient.id);
      expect(copied.toMap(), ingredient.toMap());
    });
  });

  group('IngredientModel normalizeName', () {
    test('UT05.22 - Converts uppercase name to lowercase', () {
      expect(IngredientModel.normalizeName('CARROT'), 'carrot');
    });

    test('UT05.23 - Removes leading and trailing spaces', () {
      expect(IngredientModel.normalizeName('  Carrot  '), 'carrot');
    });

    test('UT05.24 - Normalizes multiple internal spaces', () {
      expect(IngredientModel.normalizeName('Red   Onion'), 'red onion');
    });

    test('UT05.25 - Normalizes mixed case and spaces', () {
      expect(
        IngredientModel.normalizeName('  FRESH   Carrot  '),
        'fresh carrot',
      );
    });

    test('UT05.26 - Handles empty name', () {
      expect(IngredientModel.normalizeName(''), '');
    });

    test('UT05.27 - Handles whitespace-only name', () {
      expect(IngredientModel.normalizeName('     '), '');
    });

    test('UT05.28 - Normalizes tabs and newlines', () {
      expect(IngredientModel.normalizeName('Red\t\nOnion'), 'red onion');
    });

    test('UT05.29 - Preserves already normalized name', () {
      expect(IngredientModel.normalizeName('red onion'), 'red onion');
    });

    test('UT05.30 - Produces equal normalized duplicate names', () {
      final first = IngredientModel.normalizeName('Red Onion');
      final second = IngredientModel.normalizeName('  RED   ONION  ');

      expect(first, second);
    });
  });
}
