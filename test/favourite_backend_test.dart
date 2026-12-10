import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/favourites_controller.dart';
import 'package:smart_cook/models/favourite_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/services/favourite_service.dart';

FavouriteModel createFavourite({
  String id = 'recipe_001',
  String source = 'default',
}) => FavouriteModel(recipeId: id, recipeSource: source);

RecipeModel createRecipe({
  String id = 'recipe_001',
  String name = 'Rice',
  String source = 'default',
  String? ownerId,
}) => RecipeModel(
  id: id,
  name: name,
  description: 'Test recipe',
  category: 'Lunch',
  difficulty: 'Easy',
  prepTime: 5,
  cookTime: 10,
  servings: 2,
  imagePath: '',
  ingredients: const [
    RecipeIngredientModel(
      name: 'Rice',
      normalizedName: 'rice',
      quantity: 1,
      unit: 'cup',
    ),
  ],
  instructions: const ['Cook rice.'],
  source: source,
  ownerId: ownerId,
);

Future<void> waitUntil(bool Function() condition) async {
  for (var i = 0; i < 200; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  throw StateError('Expected state was not reached.');
}

class FailingFavouriteService extends FavouriteService {
  FailingFavouriteService(FirebaseFirestore firestore)
    : super(firestore: firestore);

  @override
  Future<void> addFavourite(String userId, FavouriteModel favourite) async {
    throw FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );
  }
}

void main() {
  late FakeFirebaseFirestore firestore;
  late FavouriteService service;
  const userA = 'user_a';
  const userB = 'user_b';

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = FavouriteService(firestore: firestore);
  });

  Future<FavouriteModel?> readFavourite({
    String uid = userA,
    String id = 'recipe_001',
    String source = 'default',
  }) => service.getFavourite(userId: uid, recipeId: id, recipeSource: source);

  group('FavouriteService Backend Tests', () {
    test('FBS01 - Empty collection', () async {
      expect(await service.getFavourites(userA), isEmpty);
    });
    test('FBS02 - Adds and retrieves favourite', () async {
      await service.addFavourite(userA, createFavourite());
      final result = await readFavourite();
      expect(result!.recipeId, 'recipe_001');
      expect(result.recipeSource, 'default');
    });
    test('FBS03 - Correct document path and timestamp', () async {
      await service.addFavourite(userA, createFavourite());
      final doc = await firestore
          .collection('users')
          .doc(userA)
          .collection('favourites')
          .doc('default_recipe_001')
          .get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['createdAt'], isA<Timestamp>());
      expect((await readFavourite())!.createdAt, isA<DateTime>());
    });
    test('FBS04 - Duplicate add preserves original record', () async {
      await service.addFavourite(userA, createFavourite());
      final original = await readFavourite();
      await service.addFavourite(userA, createFavourite());
      expect(await service.getFavourites(userA), hasLength(1));
      expect((await readFavourite())!.createdAt, original!.createdAt);
    });
    test('FBS05 - Distinguishes recipe sources', () async {
      await service.addFavourite(userA, createFavourite());
      await service.addFavourite(userA, createFavourite(source: 'personal'));
      expect(
        (await service.getFavourites(userA)).map((f) => f.id),
        unorderedEquals(['default_recipe_001', 'personal_recipe_001']),
      );
    });
    test('FBS06 - Missing record returns null', () async {
      expect(await readFavourite(), isNull);
    });
    test('FBS07 - Checks existence', () async {
      Future<bool> exists() => service.isFavourite(
        userId: userA,
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );
      expect(await exists(), isFalse);
      await service.addFavourite(userA, createFavourite());
      expect(await exists(), isTrue);
    });
    test('FBS08 - Removes favourite', () async {
      await service.addFavourite(userA, createFavourite());
      await service.removeFavourite(
        userId: userA,
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );
      expect(await readFavourite(), isNull);
    });
    test('FBS09 - Separates user paths', () async {
      await service.addFavourite(userA, createFavourite());
      expect(await service.getFavourites(userB), isEmpty);
      await service.addFavourite(userB, createFavourite());
      await service.removeFavourite(
        userId: userA,
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );
      expect(await service.getFavourites(userA), isEmpty);
      expect(await service.getFavourites(userB), hasLength(1));
    });
    test('FBS10 - Rejects invalid UID', () async {
      await expectLater(service.getFavourites(''), throwsArgumentError);
      await expectLater(service.getFavourites('a/b'), throwsArgumentError);
    });
    test('FBS11 - Rejects invalid recipe ID', () async {
      await expectLater(readFavourite(id: 'a/b'), throwsArgumentError);
      await expectLater(readFavourite(id: ''), throwsArgumentError);
    });
    test('FBS12 - Rejects invalid source', () async {
      await expectLater(readFavourite(source: 'invalid'), throwsArgumentError);
    });
    test('FBS13 - Rejects mismatched document ID', () async {
      await firestore
          .collection('users')
          .doc(userA)
          .collection('favourites')
          .doc('wrong')
          .set({
            'recipeId': 'recipe_001',
            'recipeSource': 'default',
            'createdAt': Timestamp.now(),
          });
      await expectLater(service.getFavourites(userA), throwsStateError);
    });
  });

  group('FavouritesController Backend Tests', () {
    late FavouritesController controller;
    setUp(() async {
      controller = FavouritesController(
        favouriteService: service,
        userId: userA,
      );
      await waitUntil(() => !controller.isLoading);
    });
    tearDown(() => controller.dispose());

    Future<void> saveRice() async {
      expect(await controller.saveFavourite(createRecipe()), isTrue);
      await waitUntil(() => controller.favouriteCount == 1);
    }

    test('FBC01 - Loads backend state', () {
      expect(controller.isBackendEnabled, isTrue);
      expect(controller.userId, userA);
      expect(controller.hasError, isFalse);
      expect(controller.favourites, isEmpty);
    });
    test('FBC02 - Saves favourite', () async {
      await saveRice();
      expect(controller.isRecipeFavourite(createRecipe()), isTrue);
      expect(await readFavourite(), isNotNull);
    });
    test('FBC03 - Removes favourite', () async {
      await saveRice();
      expect(
        await controller.deleteFavourite(
          recipeId: 'recipe_001',
          recipeSource: 'default',
        ),
        isTrue,
      );
      await waitUntil(() => !controller.hasFavourites);
      expect(await readFavourite(), isNull);
    });
    test('FBC04 - Toggles favourite', () async {
      final recipe = createRecipe();
      expect(await controller.toggleRecipeFavourite(recipe), isTrue);
      await waitUntil(() => controller.isRecipeFavourite(recipe));
      expect(await controller.toggleRecipeFavourite(recipe), isTrue);
      await waitUntil(() => !controller.isRecipeFavourite(recipe));
    });
    test('FBC05 - Rejects duplicate', () async {
      await saveRice();
      expect(await controller.saveFavourite(createRecipe()), isFalse);
      expect(controller.operationError, contains('already'));
    });
    test('FBC06 - Rejects invalid reference', () async {
      expect(await controller.saveFavourite(createRecipe(id: 'a/b')), isFalse);
      expect(
        await controller.saveFavourite(createRecipe(source: 'invalid')),
        isFalse,
      );
      expect(controller.operationError, isNotNull);
    });
    test('FBC07 - Rejects another user personal recipe', () async {
      expect(
        await controller.saveFavourite(
          createRecipe(source: 'personal', ownerId: userB),
        ),
        isFalse,
      );
      expect(await service.getFavourites(userA), isEmpty);
    });
    test('FBC08 - Saves own personal recipe reference', () async {
      expect(
        await controller.saveFavourite(
          createRecipe(source: 'personal', ownerId: userA),
        ),
        isTrue,
      );
      await waitUntil(() => controller.hasFavourites);
      expect(controller.favourites.single.isPersonal, isTrue);
    });
    test('FBC09 - Rejects missing favourite deletion', () async {
      expect(
        await controller.deleteFavourite(
          recipeId: 'missing',
          recipeSource: 'default',
        ),
        isFalse,
      );
      expect(controller.operationError, isNotNull);
    });
    test('FBC10 - Receives external additions and removals', () async {
      await service.addFavourite(userA, createFavourite());
      await waitUntil(() => controller.hasFavourites);
      await service.removeFavourite(
        userId: userA,
        recipeId: 'recipe_001',
        recipeSource: 'default',
      );
      await waitUntil(() => !controller.hasFavourites);
    });
    test('FBC11 - Reloads saved favourites', () async {
      await saveRice();
      await controller.retry();
      await waitUntil(() => !controller.isLoading);
      expect(controller.favouriteCount, 1);
    });
    test('FBC12 - Resolves and searches favourites', () async {
      await saveRice();
      controller.updateSearchQuery('RICE');
      expect(
        controller.getFilteredFavouriteRecipes(
          defaultRecipes: [createRecipe()],
          personalRecipes: [],
        ),
        hasLength(1),
      );
      controller.updateSearchQuery('pasta');
      expect(
        controller.getFilteredFavouriteRecipes(
          defaultRecipes: [createRecipe()],
          personalRecipes: [],
        ),
        isEmpty,
      );
    });
    test('FBC13 - Rejects synchronous backend writes', () {
      expect(controller.addFavourite(createRecipe()), isFalse);
      expect(controller.toggleFavourite(createRecipe()), isFalse);
    });
    test('FBC14 - Requires UID', () {
      expect(
        () => FavouritesController(favouriteService: service),
        throwsArgumentError,
      );
    });
    test('FBC15 - Resets saving state', () async {
      await saveRice();
      expect(controller.isSaving, isFalse);
      expect(controller.operationError, isNull);
    });
    test('FBC16 - Handles permission error', () async {
      final failing = FavouritesController(
        favouriteService: FailingFavouriteService(firestore),
        userId: userA,
      );
      addTearDown(failing.dispose);
      await waitUntil(() => !failing.isLoading);
      expect(await failing.saveFavourite(createRecipe()), isFalse);
      expect(failing.operationError, contains('permission'));
      expect(failing.isSaving, isFalse);
    });
    test('FBC17 - Prevents overlapping writes', () async {
      final first = controller.saveFavourite(createRecipe());
      final second = controller.saveFavourite(createRecipe(id: 'recipe_002'));
      expect(await second, isFalse);
      expect(await first, isTrue);
      await waitUntil(() => controller.favouriteCount == 1);
    });
  });
}
