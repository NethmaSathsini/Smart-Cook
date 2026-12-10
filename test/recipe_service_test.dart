import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/services/recipe_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late RecipeService service;

  final createdAt = DateTime.utc(2026, 12, 1);
  final updatedAt = DateTime.utc(2026, 12, 5);

  Map<String, dynamic> recipeData({String name = 'Vegetable Fried Rice'}) {
    return {
      'name': name,
      'description': 'A simple vegetable rice recipe.',
      'category': 'Lunch',
      'difficulty': 'Easy',
      'prepTime': 10,
      'cookTime': 15,
      'servings': 2,
      'imagePath': '',
      'ingredients': [
        {
          'name': 'Cooked Rice',
          'normalizedName': 'cooked rice',
          'quantity': 2.0,
          'unit': 'cup',
        },
        {
          'name': 'Carrot',
          'normalizedName': 'carrot',
          'quantity': 1.0,
          'unit': 'piece',
        },
      ],
      'instructions': [
        'Prepare the vegetables.',
        'Cook and mix the ingredients.',
      ],
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Future<void> addRecipe(
    String id, {
    String name = 'Vegetable Fried Rice',
  }) async {
    await firestore
        .collection('default_recipes')
        .doc(id)
        .set(recipeData(name: name));
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = RecipeService(firestore: firestore);
  });

  group('RecipeService', () {
    test('RS01 - Retrieves all default recipes', () async {
      await addRecipe('recipe_001');
      await addRecipe('recipe_002', name: 'Vegetable Pasta');

      final recipes = await service.getDefaultRecipes();

      expect(recipes.length, 2);
      expect(
        recipes.map((recipe) => recipe.id),
        unorderedEquals(['recipe_001', 'recipe_002']),
      );
    });

    test('RS02 - Returns an empty recipe collection', () async {
      final recipes = await service.getDefaultRecipes();

      expect(recipes, isEmpty);
    });

    test('RS03 - Retrieves a recipe by ID', () async {
      await addRecipe('recipe_001');

      final recipe = await service.getDefaultRecipeById('recipe_001');

      expect(recipe, isNotNull);
      expect(recipe!.id, 'recipe_001');
      expect(recipe.name, 'Vegetable Fried Rice');
    });

    test('RS04 - Returns null for a missing recipe', () async {
      final recipe = await service.getDefaultRecipeById('missing_recipe');

      expect(recipe, isNull);
    });

    test('RS05 - Maps Firestore recipe fields correctly', () async {
      await addRecipe('recipe_001');

      final recipe = (await service.getDefaultRecipeById('recipe_001'))!;

      expect(recipe.name, 'Vegetable Fried Rice');
      expect(recipe.description, 'A simple vegetable rice recipe.');
      expect(recipe.category, 'Lunch');
      expect(recipe.difficulty, 'Easy');
      expect(recipe.prepTime, 10);
      expect(recipe.cookTime, 15);
      expect(recipe.totalTime, 25);
      expect(recipe.servings, 2);
      expect(recipe.imagePath, '');
    });

    test('RS06 - Converts Firestore timestamps correctly', () async {
      await addRecipe('recipe_001');

      final recipe = (await service.getDefaultRecipeById('recipe_001'))!;

      expect(recipe.createdAt, isNotNull);
      expect(recipe.updatedAt, isNotNull);

      expect(
        recipe.createdAt!.millisecondsSinceEpoch,
        createdAt.millisecondsSinceEpoch,
      );

      expect(
        recipe.updatedAt!.millisecondsSinceEpoch,
        updatedAt.millisecondsSinceEpoch,
      );
    });

    test('RS07 - Assigns the correct recipe source', () async {
      await addRecipe('recipe_001');

      final recipe = (await service.getDefaultRecipeById('recipe_001'))!;

      expect(recipe.source, 'default');
      expect(recipe.isDefault, isTrue);
      expect(recipe.isPersonal, isFalse);
      expect(recipe.ownerId, isNull);
    });

    test('RS08 - Maps ingredients and instructions', () async {
      await addRecipe('recipe_001');

      final recipe = (await service.getDefaultRecipeById('recipe_001'))!;

      expect(recipe.ingredients.length, 2);

      final ingredient = recipe.ingredients.first;

      expect(ingredient.name, 'Cooked Rice');
      expect(ingredient.normalizedName, 'cooked rice');
      expect(ingredient.quantity, 2.0);
      expect(ingredient.unit, 'cup');

      expect(recipe.instructions.length, 2);
      expect(recipe.instructions.first, 'Prepare the vegetables.');
      expect(recipe.instructions.last, 'Cook and mix the ingredients.');
    });

    test('RS09 - Receives live recipe collection updates', () async {
      await addRecipe('recipe_001');

      final initialRecipes = await service.watchDefaultRecipes().first;

      expect(initialRecipes.length, 1);

      final updatedRecipesFuture = service.watchDefaultRecipes().firstWhere(
        (recipes) => recipes.length == 2,
      );

      await addRecipe('recipe_002', name: 'Vegetable Pasta');

      final updatedRecipes = await updatedRecipesFuture;

      expect(updatedRecipes.length, 2);
      expect(
        updatedRecipes.map((recipe) => recipe.id),
        unorderedEquals(['recipe_001', 'recipe_002']),
      );
    });

    test('RS10 - Rejects invalid recipe data', () async {
      final invalidData = recipeData();
      invalidData['prepTime'] = 'invalid';

      await firestore
          .collection('default_recipes')
          .doc('invalid_recipe')
          .set(invalidData);

      await expectLater(
        service.getDefaultRecipeById('invalid_recipe'),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
