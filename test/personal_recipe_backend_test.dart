import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/services/recipe_service.dart';

RecipeModel createRecipe({
  String id = 'personal_001',
  String ownerId = 'user_001',
  String name = 'Homemade Egg Rice',
  String source = 'personal',
  int servings = 2,
  double quantity = 2,
  int version = 1,
  List<String> instructions = const ['Heat the oil.', 'Add rice and mix well.'],
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'A simple homemade recipe.',
    category: 'Lunch',
    difficulty: 'Easy',
    prepTime: 10,
    cookTime: 15,
    servings: servings,
    imagePath: '',
    ingredients: [
      RecipeIngredientModel(
        name: 'Cooked Rice',
        normalizedName: 'cooked rice',
        quantity: quantity,
        unit: 'cup',
      ),
    ],
    instructions: instructions,
    source: source,
    ownerId: ownerId,
    version: version,
  );
}

Future<void> waitForState(
  MyRecipesController controller,
  bool Function() condition,
) async {
  if (condition()) {
    return;
  }

  final completer = Completer<void>();

  void listener() {
    if (condition() && !completer.isCompleted) {
      completer.complete();
    }
  }

  controller.addListener(listener);

  try {
    listener();

    await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    controller.removeListener(listener);
  }
}

class FailingRecipeService extends RecipeService {
  bool shouldFailLoading = true;

  FailingRecipeService({required FirebaseFirestore firestore})
    : super(firestore: firestore);

  @override
  Stream<List<RecipeModel>> watchPersonalRecipes(String userId) {
    if (shouldFailLoading) {
      return Stream<List<RecipeModel>>.error(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
    }

    return super.watchPersonalRecipes(userId);
  }

  @override
  Future<void> createPersonalRecipe(String userId, RecipeModel recipe) async {
    throw FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );
  }
}

void main() {
  late FakeFirebaseFirestore firestore;
  late RecipeService service;

  const userId = 'user_001';
  const anotherUserId = 'user_002';

  setUp(() {
    firestore = FakeFirebaseFirestore();

    service = RecipeService(firestore: firestore);
  });

  group('Personal Recipe Service - Backend', () {
    test('PRB01 - Generate unique recipe IDs', () {
      final firstId = service.generatePersonalRecipeId(userId);
      final secondId = service.generatePersonalRecipeId(userId);

      expect(firstId, isNotEmpty);
      expect(secondId, isNotEmpty);
      expect(firstId, isNot(secondId));
    });

    test('PRB02 - Create personal recipe', () async {
      final recipe = createRecipe();

      await service.createPersonalRecipe(userId, recipe);

      final document = await firestore
          .collection('users')
          .doc(userId)
          .collection('personal_recipes')
          .doc(recipe.id)
          .get();

      expect(document.exists, isTrue);
      expect(document.data()?['name'], recipe.name);
      expect(document.data()?['ownerId'], userId);
      expect(document.data()?['version'], 1);
    });

    test('PRB03 - Retrieve personal recipes', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      final recipes = await service.getPersonalRecipes(userId);

      expect(recipes.length, 1);
      expect(recipes.first.isPersonal, isTrue);
      expect(recipes.first.ownerId, userId);
    });

    test('PRB04 - Retrieve recipe by ID', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      final recipe = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      expect(recipe, isNotNull);
      expect(recipe?.name, 'Homemade Egg Rice');
      expect(recipe?.servings, 2);
    });

    test('PRB05 - Unknown recipe returns null', () async {
      final recipe = await service.getPersonalRecipeById(userId, 'unknown');

      expect(recipe, isNull);
    });

    test('PRB06 - Empty collection returns empty list', () async {
      final recipes = await service.getPersonalRecipes(userId);

      expect(recipes, isEmpty);
    });

    test('PRB07 - Map ingredients and instructions', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      final recipe = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      expect(recipe?.ingredients.length, 1);
      expect(recipe?.ingredients.first.name, 'Cooked Rice');
      expect(recipe?.ingredients.first.normalizedName, 'cooked rice');
      expect(recipe?.ingredients.first.quantity, 2);
      expect(recipe?.ingredients.first.unit, 'cup');
      expect(recipe?.instructions.length, 2);
    });

    test('PRB08 - Save creation and update timestamps', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      final recipe = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      expect(recipe?.createdAt, isNotNull);
      expect(recipe?.updatedAt, isNotNull);
    });

    test('PRB09 - Update recipe and increment version', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      await service.updatePersonalRecipe(
        userId,
        createRecipe(name: 'Updated Egg Rice'),
        expectedVersion: 1,
      );

      final recipe = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      expect(recipe?.name, 'Updated Egg Rice');
      expect(recipe?.version, 2);
    });

    test('PRB10 - Preserve owner and creation timestamp', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      final original = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      await service.updatePersonalRecipe(
        userId,
        createRecipe(name: 'Updated Recipe'),
        expectedVersion: 1,
      );

      final updated = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      expect(updated?.ownerId, original?.ownerId);

      expect(
        updated?.createdAt?.millisecondsSinceEpoch,
        original?.createdAt?.millisecondsSinceEpoch,
      );

      expect(updated?.updatedAt, isNotNull);
    });

    test('PRB11 - Delete personal recipe', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      await service.deletePersonalRecipe(userId, 'personal_001');

      final recipe = await service.getPersonalRecipeById(
        userId,
        'personal_001',
      );

      expect(recipe, isNull);
    });

    test('PRB12 - Delete related favourite document', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      final favouriteReference = firestore
          .collection('users')
          .doc(userId)
          .collection('favourites')
          .doc('personal_personal_001');

      await favouriteReference.set({
        'recipeId': 'personal_001',
        'recipeSource': 'personal',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await service.deletePersonalRecipe(userId, 'personal_001');

      expect((await favouriteReference.get()).exists, isFalse);

      expect(
        await service.getPersonalRecipeById(userId, 'personal_001'),
        isNull,
      );
    });

    test('PRB13 - Retrieve recipes for correct user', () async {
      await service.createPersonalRecipe(userId, createRecipe());

      await service.createPersonalRecipe(
        anotherUserId,
        createRecipe(ownerId: anotherUserId, name: 'Another User Recipe'),
      );

      final firstUserRecipes = await service.getPersonalRecipes(userId);

      final secondUserRecipes = await service.getPersonalRecipes(anotherUserId);

      expect(firstUserRecipes.length, 1);
      expect(secondUserRecipes.length, 1);

      expect(firstUserRecipes.first.ownerId, userId);
      expect(secondUserRecipes.first.ownerId, anotherUserId);

      expect(secondUserRecipes.first.name, 'Another User Recipe');
    });

    test('PRB14 - Reject incorrect recipe owner', () async {
      await expectLater(
        service.createPersonalRecipe(
          userId,
          createRecipe(ownerId: anotherUserId),
        ),
        throwsArgumentError,
      );

      expect(await service.getPersonalRecipes(userId), isEmpty);
    });

    test('PRB15 - Reject default recipe source', () async {
      await expectLater(
        service.createPersonalRecipe(userId, createRecipe(source: 'default')),
        throwsArgumentError,
      );
    });

    test('PRB16 - Reject empty recipe name', () async {
      await expectLater(
        service.createPersonalRecipe(userId, createRecipe(name: '')),
        throwsArgumentError,
      );
    });

    test('PRB17 - Reject invalid serving size', () async {
      await expectLater(
        service.createPersonalRecipe(userId, createRecipe(servings: 0)),
        throwsArgumentError,
      );
    });

    test('PRB18 - Reject invalid ingredient quantity', () async {
      await expectLater(
        service.createPersonalRecipe(userId, createRecipe(quantity: 0)),
        throwsArgumentError,
      );
    });

    test('PRB19 - Reject empty instructions', () async {
      await expectLater(
        service.createPersonalRecipe(userId, createRecipe(instructions: [])),
        throwsArgumentError,
      );
    });

    test('PRB20 - Reject invalid expected version', () async {
      await expectLater(
        service.updatePersonalRecipe(
          userId,
          createRecipe(),
          expectedVersion: 0,
        ),
        throwsArgumentError,
      );
    });

    test('PRB21 - Reject invalid user ID', () {
      expect(() => service.generatePersonalRecipeId(''), throwsArgumentError);

      expect(
        () => service.generatePersonalRecipeId('user/invalid'),
        throwsArgumentError,
      );
    });

    test('PRB22 - Reject invalid recipe ID', () async {
      await expectLater(
        service.createPersonalRecipe(userId, createRecipe(id: '')),
        throwsArgumentError,
      );
    });

    test('PRB23 - Stream receives newly created recipe', () async {
      final result = service
          .watchPersonalRecipes(userId)
          .firstWhere((recipes) => recipes.isNotEmpty)
          .timeout(const Duration(seconds: 5));

      await service.createPersonalRecipe(userId, createRecipe());

      final recipes = await result;

      expect(recipes.length, 1);
      expect(recipes.first.name, 'Homemade Egg Rice');
    });
  });

  group('My Recipes Controller - Backend', () {
    late MyRecipesController controller;

    setUp(() async {
      controller = MyRecipesController(recipeService: service, userId: userId);

      await waitForState(controller, () => !controller.isLoading);
    });

    tearDown(() {
      controller.dispose();
    });

    test('PRB24 - Initialize backend controller', () {
      expect(controller.isBackendEnabled, isTrue);
      expect(controller.userId, userId);
      expect(controller.isLoading, isFalse);
      expect(controller.hasError, isFalse);
      expect(controller.recipes, isEmpty);
    });

    test('PRB25 - Backend requires authenticated user ID', () {
      expect(
        () => MyRecipesController(recipeService: service),
        throwsArgumentError,
      );
    });

    test('PRB26 - Create recipe through controller', () async {
      final success = await controller.createRecipe(createRecipe());

      await waitForState(controller, () => controller.recipeCount == 1);

      expect(success, isTrue);
      expect(controller.isSaving, isFalse);
      expect(controller.operationError, isNull);
      expect(controller.recipeCount, 1);
    });

    test('PRB27 - Update recipe through controller', () async {
      await controller.createRecipe(createRecipe());

      await waitForState(controller, () => controller.recipeCount == 1);

      final success = await controller.saveUpdatedRecipe(
        createRecipe(name: 'Updated Egg Rice'),
        expectedVersion: 1,
      );

      await waitForState(
        controller,
        () => controller.getRecipeById('personal_001')?.version == 2,
      );

      expect(success, isTrue);

      expect(
        controller.getRecipeById('personal_001')?.name,
        'Updated Egg Rice',
      );
    });

    test('PRB28 - Delete recipe through controller', () async {
      await controller.createRecipe(createRecipe());

      await waitForState(controller, () => controller.recipeCount == 1);

      final success = await controller.removeRecipe('personal_001');

      await waitForState(controller, () => controller.recipes.isEmpty);

      expect(success, isTrue);
      expect(controller.hasRecipes, isFalse);
    });

    test('PRB29 - Reject duplicate recipe ID', () async {
      await controller.createRecipe(createRecipe());

      await waitForState(controller, () => controller.recipeCount == 1);

      final success = await controller.createRecipe(createRecipe());

      expect(success, isFalse);
      expect(controller.operationError, isNotNull);
      expect(controller.recipeCount, 1);
    });

    test('PRB30 - Reject incorrect recipe owner', () async {
      final success = await controller.createRecipe(
        createRecipe(ownerId: anotherUserId),
      );

      expect(success, isFalse);
      expect(controller.operationError, isNotNull);
      expect(controller.recipes, isEmpty);
    });

    test('PRB31 - Reject stale recipe version', () async {
      await controller.createRecipe(createRecipe());

      await waitForState(controller, () => controller.recipeCount == 1);

      final success = await controller.saveUpdatedRecipe(
        createRecipe(name: 'Invalid Update'),
        expectedVersion: 2,
      );

      expect(success, isFalse);
      expect(controller.operationError, isNotNull);

      expect(
        controller.getRecipeById('personal_001')?.name,
        'Homemade Egg Rice',
      );
    });

    test('PRB32 - Reject deletion of unknown recipe', () async {
      final success = await controller.removeRecipe('unknown');

      expect(success, isFalse);
      expect(controller.operationError, isNotNull);
    });

    test('PRB33 - Handle invalid recipe details', () async {
      final success = await controller.createRecipe(createRecipe(servings: 0));

      expect(success, isFalse);
      expect(controller.operationError, isNotNull);
      expect(controller.isSaving, isFalse);
    });

    test('PRB34 - Prevent synchronous backend modification', () {
      expect(controller.addRecipe(createRecipe()), isFalse);
      expect(controller.updateRecipe(createRecipe()), isFalse);
      expect(controller.deleteRecipe('personal_001'), isFalse);
    });

    test('PRB35 - Search backend recipes', () async {
      await controller.createRecipe(createRecipe());

      await waitForState(controller, () => controller.recipeCount == 1);

      controller.updateSearchQuery('egg');

      expect(controller.resultCount, 1);

      controller.updateSearchQuery('pizza');

      expect(controller.resultCount, 0);
      expect(controller.recipeCount, 1);
    });

    test('PRB36 - Saving state resets after operation', () async {
      final savingStates = <bool>[];

      controller.addListener(() {
        savingStates.add(controller.isSaving);
      });

      await controller.createRecipe(createRecipe());

      expect(savingStates, contains(true));
      expect(controller.isSaving, isFalse);
    });
  });

  group('Personal Recipe Backend - Error Handling', () {
    late FailingRecipeService failingService;
    late MyRecipesController controller;

    setUp(() {
      failingService = FailingRecipeService(firestore: firestore);

      controller = MyRecipesController(
        recipeService: failingService,
        userId: userId,
      );
    });

    tearDown(() {
      controller.dispose();
    });

    test('PRB37 - Handle recipe loading error', () async {
      await waitForState(controller, () => !controller.isLoading);

      expect(controller.hasError, isTrue);
      expect(controller.errorMessage, isNotNull);
      expect(controller.isLoading, isFalse);
    });

    test('PRB38 - Retry after loading failure', () async {
      await waitForState(controller, () => controller.hasError);

      await service.createPersonalRecipe(userId, createRecipe());

      failingService.shouldFailLoading = false;

      await controller.retry();

      await waitForState(
        controller,
        () => !controller.isLoading && !controller.hasError,
      );

      expect(controller.recipeCount, 1);
      expect(controller.errorMessage, isNull);
    });

    test('PRB39 - Handle database permission error', () async {
      await waitForState(controller, () => !controller.isLoading);

      final success = await controller.createRecipe(createRecipe());

      expect(success, isFalse);
      expect(controller.isSaving, isFalse);
      expect(controller.operationError, contains('Permission denied'));
      expect(controller.recipes, isEmpty);
    });
  });
}
