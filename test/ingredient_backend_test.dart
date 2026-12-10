import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/services/ingredient_service.dart';

IngredientModel createTestIngredient({
  String id = 'ingredient_001',
  String name = 'Carrot',
  double quantity = 2,
  String unit = 'piece',
  int version = 1,
}) {
  return IngredientModel(
    id: id,
    name: name,
    normalizedName: IngredientModel.normalizeName(name),
    quantity: quantity,
    unit: unit,
    version: version,
  );
}

Future<void> waitUntil(bool Function() condition) async {
  for (var i = 0; i < 200; i++) {
    if (condition()) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  throw StateError('Expected state was not reached.');
}

void main() {
  late FakeFirebaseFirestore firestore;
  late IngredientService service;

  const userA = 'user_a';
  const userB = 'user_b';

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = IngredientService(firestore: firestore);
  });

  group('IngredientService Backend Tests', () {
    test('IBS01 - Generates a valid ingredient ID', () {
      final id = service.generateIngredientId(userA);

      expect(id, isNotEmpty);
    });

    test('IBS02 - Generates different ingredient IDs', () {
      final first = service.generateIngredientId(userA);
      final second = service.generateIngredientId(userA);

      expect(first, isNot(second));
    });

    test('IBS03 - Returns an empty ingredient collection', () async {
      final ingredients = await service.getIngredients(userA);

      expect(ingredients, isEmpty);
    });

    test('IBS04 - Creates an ingredient', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result, isNotNull);
      expect(result!.name, 'Carrot');
      expect(result.quantity, 2);
      expect(result.unit, 'piece');
    });

    test('IBS05 - Saves ingredients under the correct UID', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      final document = await firestore
          .collection('users')
          .doc(userA)
          .collection('ingredients')
          .doc(ingredient.id)
          .get();

      expect(document.exists, isTrue);
      expect(document.data()!['name'], 'Carrot');
    });

    test('IBS06 - Saves normalized ingredient name', () async {
      final ingredient = createTestIngredient(name: 'Cooked Rice', unit: 'cup');

      await service.createIngredient(userA, ingredient);

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result!.normalizedName, 'cooked rice');
    });

    test('IBS07 - Sets initial version to one', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result!.version, 1);
    });

    test('IBS08 - Saves creation and update timestamps', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result!.createdAt, isA<DateTime>());
      expect(result.updatedAt, isA<DateTime>());
    });

    test('IBS09 - Retrieves multiple ingredients', () async {
      await service.createIngredient(userA, createTestIngredient());

      await service.createIngredient(
        userA,
        createTestIngredient(id: 'ingredient_002', name: 'Tomato'),
      );

      final ingredients = await service.getIngredients(userA);

      expect(ingredients.length, 2);
      expect(
        ingredients.map((item) => item.name),
        containsAll(['Carrot', 'Tomato']),
      );
    });

    test('IBS10 - Returns null for missing ingredient', () async {
      final result = await service.getIngredientById(
        userA,
        'missing_ingredient',
      );

      expect(result, isNull);
    });

    test('IBS11 - Updates ingredient details', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      final updated = ingredient.copyWith(quantity: 3);

      await service.updateIngredient(userA, updated, expectedVersion: 1);

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result!.quantity, 3);
    });

    test('IBS12 - Increments version after update', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      await service.updateIngredient(
        userA,
        ingredient.copyWith(quantity: 5),
        expectedVersion: 1,
      );

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result!.version, 2);
    });

    test('IBS13 - Preserves original creation timestamp', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      final original = await service.getIngredientById(userA, ingredient.id);

      await service.updateIngredient(
        userA,
        ingredient.copyWith(quantity: 4),
        expectedVersion: 1,
      );

      final updated = await service.getIngredientById(userA, ingredient.id);

      expect(updated!.createdAt, original!.createdAt);
    });

    test('IBS14 - Deletes an ingredient', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);

      await service.deleteIngredient(userA, ingredient.id);

      final result = await service.getIngredientById(userA, ingredient.id);

      expect(result, isNull);
    });

    test('IBS15 - Separates ingredients by user ID', () async {
      await service.createIngredient(userA, createTestIngredient());

      await service.createIngredient(
        userB,
        createTestIngredient(name: 'Tomato'),
      );

      final first = await service.getIngredients(userA);
      final second = await service.getIngredients(userB);

      expect(first.single.name, 'Carrot');
      expect(second.single.name, 'Tomato');
    });

    test('IBS16 - Deletion does not affect another user', () async {
      final ingredient = createTestIngredient();

      await service.createIngredient(userA, ingredient);
      await service.createIngredient(userB, ingredient);

      await service.deleteIngredient(userA, ingredient.id);

      expect(await service.getIngredients(userA), isEmpty);
      expect((await service.getIngredients(userB)).length, 1);
    });

    test('IBS17 - Rejects empty user ID', () async {
      await expectLater(service.getIngredients(''), throwsArgumentError);
    });

    test('IBS18 - Rejects invalid ingredient ID', () async {
      await expectLater(
        service.getIngredientById(userA, 'invalid/id'),
        throwsArgumentError,
      );
    });

    test('IBS19 - Rejects empty ingredient name', () async {
      await expectLater(
        service.createIngredient(userA, createTestIngredient(name: '')),
        throwsArgumentError,
      );
    });

    test('IBS20 - Rejects zero quantity', () async {
      await expectLater(
        service.createIngredient(userA, createTestIngredient(quantity: 0)),
        throwsArgumentError,
      );
    });

    test('IBS21 - Rejects negative quantity', () async {
      await expectLater(
        service.createIngredient(userA, createTestIngredient(quantity: -2)),
        throwsArgumentError,
      );
    });

    test('IBS22 - Rejects invalid measurement unit', () async {
      await expectLater(
        service.createIngredient(userA, createTestIngredient(unit: 'invalid')),
        throwsArgumentError,
      );
    });

    test('IBS23 - Rejects invalid expected version', () async {
      await expectLater(
        service.updateIngredient(
          userA,
          createTestIngredient(),
          expectedVersion: 0,
        ),
        throwsArgumentError,
      );
    });

    test('IBS24 - Receives real-time ingredient updates', () async {
      final stream = service.watchIngredients(userA);

      final expectation = expectLater(
        stream,
        emitsInOrder([isEmpty, hasLength(1)]),
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));

      await service.createIngredient(userA, createTestIngredient());

      await expectation;
    });

    test('IBS25 - Maps Firestore numeric quantities', () async {
      await firestore
          .collection('users')
          .doc(userA)
          .collection('ingredients')
          .doc('ingredient_001')
          .set({
            'name': 'Carrot',
            'normalizedName': 'carrot',
            'quantity': 2,
            'unit': 'piece',
            'createdAt': Timestamp.now(),
            'updatedAt': Timestamp.now(),
            'version': 1,
          });

      final result = await service.getIngredientById(userA, 'ingredient_001');

      expect(result!.quantity, isA<double>());
      expect(result.quantity, 2.0);
    });
  });

  group('IngredientsController Backend Tests', () {
    late IngredientsController controller;

    setUp(() async {
      controller = IngredientsController(
        ingredientService: service,
        userId: userA,
      );

      await waitUntil(() => !controller.isLoading);
    });

    tearDown(() {
      controller.dispose();
    });

    Future<bool> addCarrot() {
      return controller.createIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 2,
        unit: 'piece',
      );
    }

    test('IBC01 - Enables backend mode', () {
      expect(controller.isBackendEnabled, isTrue);
      expect(controller.userId, userA);
    });

    test('IBC02 - Loads an empty ingredient collection', () {
      expect(controller.isLoading, isFalse);
      expect(controller.ingredients, isEmpty);
      expect(controller.hasError, isFalse);
    });

    test('IBC03 - Creates an ingredient through backend', () async {
      final result = await addCarrot();

      expect(result, isTrue);

      await waitUntil(() => controller.ingredientCount == 1);

      expect(controller.ingredients.single.name, 'Carrot');
    });

    test('IBC04 - Updates ingredient through backend', () async {
      await addCarrot();

      await waitUntil(() => controller.ingredientCount == 1);

      final result = await controller.saveUpdatedIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 3,
        unit: 'piece',
        expectedVersion: 1,
      );

      expect(result, isTrue);

      await waitUntil(() => controller.ingredients.single.quantity == 3);

      expect(controller.ingredients.single.version, 2);
    });

    test('IBC05 - Deletes ingredient through backend', () async {
      await addCarrot();

      await waitUntil(() => controller.ingredientCount == 1);

      final result = await controller.removeIngredient('ingredient_001');

      expect(result, isTrue);

      await waitUntil(() => controller.ingredients.isEmpty);

      expect(controller.ingredientCount, 0);
    });

    test('IBC06 - Rejects duplicate ingredient name', () async {
      await addCarrot();

      await waitUntil(() => controller.ingredientCount == 1);

      final result = await controller.createIngredient(
        id: 'ingredient_002',
        name: 'Carrot',
        quantity: 3,
        unit: 'piece',
      );

      expect(result, isFalse);
      expect(controller.operationError, isNotNull);
    });

    test('IBC07 - Rejects case-insensitive duplicate', () async {
      await addCarrot();

      await waitUntil(() => controller.ingredientCount == 1);

      final result = await controller.createIngredient(
        id: 'ingredient_002',
        name: 'CARROT',
        quantity: 3,
        unit: 'piece',
      );

      expect(result, isFalse);
    });

    test('IBC08 - Rejects invalid quantity', () async {
      final result = await controller.createIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 0,
        unit: 'piece',
      );

      expect(result, isFalse);
      expect(controller.operationError, isNotNull);
    });

    test('IBC09 - Rejects stale ingredient version', () async {
      await addCarrot();

      await waitUntil(() => controller.ingredientCount == 1);

      final result = await controller.saveUpdatedIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 5,
        unit: 'piece',
        expectedVersion: 2,
      );

      expect(result, isFalse);
      expect(controller.operationError, contains('changed'));
    });

    test('IBC10 - Rejects deletion of missing ingredient', () async {
      final result = await controller.removeIngredient('missing_ingredient');

      expect(result, isFalse);
      expect(controller.operationError, isNotNull);
    });

    test('IBC11 - Searches backend ingredients', () async {
      await addCarrot();

      await controller.createIngredient(
        id: 'ingredient_002',
        name: 'Tomato',
        quantity: 2,
        unit: 'piece',
      );

      await waitUntil(() => controller.ingredientCount == 2);

      controller.updateSearchQuery('carrot');

      expect(controller.filteredIngredients.length, 1);
      expect(controller.filteredIngredients.single.name, 'Carrot');
    });

    test('IBC12 - Provides normalized names for recommendations', () async {
      await addCarrot();

      await waitUntil(() => controller.ingredientCount == 1);

      expect(controller.availableIngredientNames, contains('carrot'));
    });

    test('IBC13 - Receives external database changes', () async {
      await service.createIngredient(userA, createTestIngredient());

      await waitUntil(() => controller.ingredientCount == 1);

      expect(controller.ingredients.single.name, 'Carrot');
    });

    test('IBC14 - Does not load another user ingredients', () async {
      await service.createIngredient(userB, createTestIngredient());

      await controller.retry();

      await waitUntil(() => !controller.isLoading);

      expect(controller.ingredients, isEmpty);
    });

    test('IBC15 - Rejects synchronous writes in backend mode', () {
      final result = controller.addIngredient(
        id: 'ingredient_001',
        name: 'Carrot',
        quantity: 2,
        unit: 'piece',
      );

      expect(result, isFalse);
      expect(controller.ingredients, isEmpty);
    });

    test('IBC16 - Resets saving state after successful operation', () async {
      await addCarrot();

      expect(controller.isSaving, isFalse);
      expect(controller.operationError, isNull);
    });

    test('IBC17 - Requires user ID when backend is enabled', () {
      expect(
        () => IngredientsController(ingredientService: service),
        throwsArgumentError,
      );
    });
  });
}
