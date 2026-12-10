import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/ingredients_controller.dart';
import 'package:smart_cook/controllers/recommendations_controller.dart';
import 'package:smart_cook/models/ingredient_model.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/services/ingredient_service.dart';

Future<void> waitUntil(bool Function() condition) async {
  for (var i = 0; i < 200; i++) {
    if (condition()) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  throw StateError('Expected state was not reached.');
}

RecipeModel createRecipe() {
  return RecipeModel(
    id: 'recipe_001',
    name: 'Test Fried Rice',
    description: 'Recipe for backend testing.',
    category: 'Lunch',
    difficulty: 'Easy',
    prepTime: 10,
    cookTime: 15,
    servings: 2,
    imagePath: '',
    ingredients: ['Rice', 'Carrot', 'Oil', 'Salt', 'Egg']
        .map(
          (name) => RecipeIngredientModel(
            name: name,
            normalizedName: IngredientModel.normalizeName(name),
            quantity: 1,
            unit: 'g',
          ),
        )
        .toList(),
    instructions: ['Prepare the ingredients.'],
    source: 'default',
  );
}

void main() {
  const userId = 'test_user';

  late FakeFirebaseFirestore firestore;
  late IngredientService service;
  late IngredientsController ingredients;
  late RecommendationsController recommendations;

  setUp(() async {
    firestore = FakeFirebaseFirestore();

    service = IngredientService(firestore: firestore);

    ingredients = IngredientsController(
      ingredientService: service,
      userId: userId,
    );

    recommendations = RecommendationsController(
      ingredientsController: ingredients,
      defaultRecipes: [createRecipe()],
    );

    await waitUntil(() => !ingredients.isLoading);
  });

  tearDown(() {
    recommendations.dispose();
    ingredients.dispose();
  });

  Future<void> addIngredient(String id, String name) async {
    await service.createIngredient(
      userId,
      IngredientModel(
        id: id,
        name: name,
        normalizedName: IngredientModel.normalizeName(name),
        quantity: 1,
        unit: 'g',
      ),
    );
  }

  group('Reactive Recommendation Backend Tests', () {
    test('RB01 - Loads empty available ingredients', () {
      expect(recommendations.availableIngredientCount, 0);
      expect(recommendations.recommendations, isEmpty);
    });

    test('RB02 - Completes backend loading', () {
      expect(recommendations.isLoading, isFalse);
      expect(recommendations.errorMessage, isNull);
    });

    test('RB03 - Reacts to a new database ingredient', () async {
      await addIngredient('i1', 'Rice');

      await waitUntil(() => recommendations.availableIngredientCount == 1);

      expect(recommendations.recommendationCount, 1);
      expect(recommendations.recommendations.single.matchPercentage, 20);
    });

    test('RB04 - Updates match percentage automatically', () async {
      await addIngredient('i1', 'Rice');
      await addIngredient('i2', 'Carrot');

      await waitUntil(() => recommendations.availableIngredientCount == 2);

      expect(recommendations.recommendations.single.matchPercentage, 40);
    });

    test('RB05 - Generates a high match', () async {
      await addIngredient('i1', 'Rice');
      await addIngredient('i2', 'Carrot');
      await addIngredient('i3', 'Oil');
      await addIngredient('i4', 'Salt');

      await waitUntil(() => recommendations.availableIngredientCount == 4);

      expect(recommendations.highMatchCount, 1);
      expect(recommendations.recommendations.single.matchPercentage, 80);
    });

    test('RB06 - Generates a full match', () async {
      await addIngredient('i1', 'Rice');
      await addIngredient('i2', 'Carrot');
      await addIngredient('i3', 'Oil');
      await addIngredient('i4', 'Salt');
      await addIngredient('i5', 'Egg');

      await waitUntil(() => recommendations.availableIngredientCount == 5);

      expect(recommendations.fullMatchCount, 1);
      expect(recommendations.recommendations.single.matchPercentage, 100);
    });

    test('RB07 - Identifies missing ingredients', () async {
      await addIngredient('i1', 'Rice');

      await waitUntil(() => recommendations.hasRecommendations);

      expect(recommendations.recommendations.single.missingCount, 4);
    });

    test('RB08 - Reacts to ingredient deletion', () async {
      await addIngredient('i1', 'Rice');

      await waitUntil(() => recommendations.hasRecommendations);

      await service.deleteIngredient(userId, 'i1');

      await waitUntil(() => !recommendations.hasIngredients);

      expect(recommendations.recommendations, isEmpty);
    });

    test('RB09 - Excludes unrelated ingredients', () async {
      await addIngredient('i1', 'Banana');

      await waitUntil(() => recommendations.hasIngredients);

      expect(recommendations.recommendations, isEmpty);
    });

    test('RB10 - Normalizes backend ingredient names', () async {
      await addIngredient('i1', 'RICE');

      await waitUntil(() => recommendations.hasRecommendations);

      expect(recommendations.availableIngredientNames, contains('rice'));
    });

    test('RB11 - Preserves filter during database updates', () async {
      recommendations.updateFilter('Full Match');

      await addIngredient('i1', 'Rice');

      await waitUntil(() => recommendations.hasRecommendations);

      expect(recommendations.selectedFilter, 'Full Match');
      expect(recommendations.filteredRecommendations, isEmpty);
      expect(recommendations.recommendationCount, 1);
    });

    test('RB12 - Notifies listeners after backend changes', () async {
      var notifications = 0;

      recommendations.addListener(() {
        notifications++;
      });

      await addIngredient('i1', 'Rice');

      await waitUntil(() => recommendations.hasRecommendations);

      expect(notifications, greaterThan(0));
    });

    test('RB13 - Reacts to ingredient name updates', () async {
      await addIngredient('i1', 'Banana');

      await waitUntil(() => recommendations.hasIngredients);

      await service.updateIngredient(
        userId,
        IngredientModel(
          id: 'i1',
          name: 'Rice',
          normalizedName: 'rice',
          quantity: 1,
          unit: 'g',
        ),
        expectedVersion: 1,
      );

      await waitUntil(() => recommendations.hasRecommendations);

      expect(recommendations.recommendations.single.matchPercentage, 20);
    });

    test('RB14 - Excludes another user ingredients', () async {
      await service.createIngredient(
        'another_user',
        IngredientModel(
          id: 'other_i1',
          name: 'Rice',
          normalizedName: 'rice',
          quantity: 1,
          unit: 'g',
        ),
      );

      await addIngredient('i1', 'Banana');

      await waitUntil(() => recommendations.hasIngredients);

      expect(recommendations.availableIngredientNames, {'banana'});

      expect(recommendations.recommendations, isEmpty);
    });

    test('RB15 - Handles retry without backend errors', () async {
      await recommendations.retry();

      expect(recommendations.errorMessage, isNull);
      expect(recommendations.isLoading, isFalse);
    });
  });
}
