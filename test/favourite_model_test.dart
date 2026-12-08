import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/models/favourite_model.dart';

void main() {
  final createdAt = DateTime(2026, 12, 8, 10, 30);

  group('Favourite Model Tests', () {
    test('FM01 - Create default recipe favourite', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
        createdAt: createdAt,
      );

      expect(favourite.recipeId, 'recipe_001');
      expect(favourite.recipeSource, 'default');
      expect(favourite.createdAt, createdAt);
    });

    test('FM02 - Create personal recipe favourite', () {
      final favourite = FavouriteModel(
        recipeId: 'personal_001',
        recipeSource: 'personal',
      );

      expect(favourite.recipeId, 'personal_001');
      expect(favourite.recipeSource, 'personal');
    });

    test('FM03 - Identify default recipe source', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      expect(favourite.isDefault, isTrue);
      expect(favourite.isPersonal, isFalse);
    });

    test('FM04 - Identify personal recipe source', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'personal',
      );

      expect(favourite.isPersonal, isTrue);
      expect(favourite.isDefault, isFalse);
    });

    test('FM05 - Generate default favourite ID', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      expect(favourite.id, 'default_recipe_001');
    });

    test('FM06 - Generate personal favourite ID', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'personal',
      );

      expect(favourite.id, 'personal_recipe_001');
    });

    test('FM07 - Generate ID using static method', () {
      final id = FavouriteModel.generateId(
        recipeId: 'recipe_002',
        recipeSource: 'default',
      );

      expect(id, 'default_recipe_002');
    });

    test('FM08 - Same recipe and source generate the same ID', () {
      final first = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      final second = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      expect(first.id, second.id);
    });

    test('FM09 - Different sources generate different IDs', () {
      final first = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      final second = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'personal',
      );

      expect(first.id, isNot(second.id));
    });

    test('FM10 - Different recipes generate different IDs', () {
      final first = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      final second = FavouriteModel(
        recipeId: 'recipe_002',
        recipeSource: 'default',
      );

      expect(first.id, isNot(second.id));
    });

    test('FM11 - Reject empty recipe ID', () {
      expect(
        () => FavouriteModel(recipeId: '', recipeSource: 'default'),
        throwsArgumentError,
      );
    });

    test('FM12 - Reject whitespace-only recipe ID', () {
      expect(
        () => FavouriteModel(recipeId: '   ', recipeSource: 'default'),
        throwsArgumentError,
      );
    });

    test('FM13 - Reject unsupported recipe source', () {
      expect(
        () => FavouriteModel(recipeId: 'recipe_001', recipeSource: 'unknown'),
        throwsArgumentError,
      );
    });

    test('FM14 - Reject empty recipe source', () {
      expect(
        () => FavouriteModel(recipeId: 'recipe_001', recipeSource: ''),
        throwsArgumentError,
      );
    });

    test('FM15 - Reject whitespace-only recipe source', () {
      expect(
        () => FavouriteModel(recipeId: 'recipe_001', recipeSource: '   '),
        throwsArgumentError,
      );
    });

    test('FM16 - Reject incorrectly capitalized source', () {
      expect(
        () => FavouriteModel(recipeId: 'recipe_001', recipeSource: 'Default'),
        throwsArgumentError,
      );
    });

    test('FM17 - Allow optional creation date', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      expect(favourite.createdAt, isNull);
    });

    test('FM18 - Convert default favourite to Map', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
        createdAt: createdAt,
      );

      expect(favourite.toMap(), {
        'recipeId': 'recipe_001',
        'recipeSource': 'default',
        'createdAt': createdAt,
      });
    });

    test('FM19 - Convert personal favourite to Map', () {
      final favourite = FavouriteModel(
        recipeId: 'personal_001',
        recipeSource: 'personal',
        createdAt: createdAt,
      );

      expect(favourite.toMap(), {
        'recipeId': 'personal_001',
        'recipeSource': 'personal',
        'createdAt': createdAt,
      });
    });

    test('FM20 - Convert favourite with null date to Map', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      expect(favourite.toMap()['createdAt'], isNull);
    });

    test('FM21 - Create default favourite from Map', () {
      final favourite = FavouriteModel.fromMap({
        'recipeId': 'recipe_001',
        'recipeSource': 'default',
        'createdAt': createdAt,
      });

      expect(favourite.recipeId, 'recipe_001');
      expect(favourite.recipeSource, 'default');
      expect(favourite.createdAt, createdAt);
      expect(favourite.id, 'default_recipe_001');
    });

    test('FM22 - Create personal favourite from Map', () {
      final favourite = FavouriteModel.fromMap({
        'recipeId': 'personal_001',
        'recipeSource': 'personal',
        'createdAt': createdAt,
      });

      expect(favourite.recipeId, 'personal_001');
      expect(favourite.isPersonal, isTrue);
      expect(favourite.createdAt, createdAt);
    });

    test('FM23 - Create favourite from Map with null date', () {
      final favourite = FavouriteModel.fromMap({
        'recipeId': 'recipe_001',
        'recipeSource': 'default',
        'createdAt': null,
      });

      expect(favourite.createdAt, isNull);
    });

    test('FM24 - Create favourite from Map without date', () {
      final favourite = FavouriteModel.fromMap({
        'recipeId': 'recipe_001',
        'recipeSource': 'default',
      });

      expect(favourite.createdAt, isNull);
    });

    test('FM25 - Reject invalid recipe ID from Map', () {
      expect(
        () =>
            FavouriteModel.fromMap({'recipeId': '', 'recipeSource': 'default'}),
        throwsArgumentError,
      );
    });

    test('FM26 - Reject invalid recipe source from Map', () {
      expect(
        () => FavouriteModel.fromMap({
          'recipeId': 'recipe_001',
          'recipeSource': 'unknown',
        }),
        throwsArgumentError,
      );
    });

    test('FM27 - Preserve default favourite after Map conversion', () {
      final original = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
        createdAt: createdAt,
      );

      final restored = FavouriteModel.fromMap(original.toMap());

      expect(restored.recipeId, original.recipeId);
      expect(restored.recipeSource, original.recipeSource);
      expect(restored.createdAt, original.createdAt);
      expect(restored.id, original.id);
      expect(restored.toMap(), original.toMap());
    });

    test('FM28 - Preserve personal favourite after Map conversion', () {
      final original = FavouriteModel(
        recipeId: 'personal_001',
        recipeSource: 'personal',
        createdAt: createdAt,
      );

      final restored = FavouriteModel.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.isPersonal, isTrue);
      expect(restored.toMap(), original.toMap());
    });

    test('FM29 - Generated ID is not stored in Map', () {
      final favourite = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );

      expect(favourite.toMap().containsKey('id'), isFalse);
    });

    test('FM30 - Favourite ID does not depend on creation date', () {
      final first = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
        createdAt: createdAt,
      );

      final second = FavouriteModel(
        recipeId: 'recipe_001',
        recipeSource: 'default',
        createdAt: createdAt.add(const Duration(days: 1)),
      );

      expect(first.id, second.id);
    });
  });
}
