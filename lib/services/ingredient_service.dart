import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/recipe_constants.dart';
import '../models/ingredient_model.dart';

class IngredientService {
  final FirebaseFirestore _firestore;

  IngredientService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _ingredients(String userId) {
    _validateUserId(userId);

    return _firestore.collection('users').doc(userId).collection('ingredients');
  }

  void _validateUserId(String userId) {
    if (userId.trim().isEmpty || userId.contains('/')) {
      throw ArgumentError('Invalid user ID.');
    }
  }

  void _validateIngredientId(String ingredientId) {
    if (ingredientId.trim().isEmpty || ingredientId.contains('/')) {
      throw ArgumentError('Invalid ingredient ID.');
    }
  }

  void _validateIngredient(String userId, IngredientModel ingredient) {
    _validateUserId(userId);
    _validateIngredientId(ingredient.id);

    if (ingredient.name.trim().isEmpty ||
        ingredient.name.length > 100 ||
        ingredient.normalizedName.isEmpty ||
        ingredient.normalizedName.length > 100 ||
        ingredient.normalizedName !=
            IngredientModel.normalizeName(ingredient.name) ||
        !ingredient.quantity.isFinite ||
        ingredient.quantity <= 0 ||
        !RecipeConstants.units.contains(ingredient.unit) ||
        ingredient.version < 1) {
      throw ArgumentError('Invalid ingredient details.');
    }
  }

  IngredientModel _mapIngredient(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError('Ingredient data is missing.');
    }

    final map = Map<String, dynamic>.from(data);

    final createdAt = map['createdAt'];
    final updatedAt = map['updatedAt'];

    if (createdAt is Timestamp) {
      map['createdAt'] = createdAt.toDate();
    }

    if (updatedAt is Timestamp) {
      map['updatedAt'] = updatedAt.toDate();
    }

    return IngredientModel.fromMap(id: document.id, map: map);
  }

  String generateIngredientId(String userId) {
    return _ingredients(userId).doc().id;
  }

  Future<List<IngredientModel>> getIngredients(String userId) async {
    final snapshot = await _ingredients(userId).get();

    return List<IngredientModel>.unmodifiable(
      snapshot.docs.map(_mapIngredient),
    );
  }

  Stream<List<IngredientModel>> watchIngredients(String userId) {
    return _ingredients(userId).snapshots().map(
      (snapshot) =>
          List<IngredientModel>.unmodifiable(snapshot.docs.map(_mapIngredient)),
    );
  }

  Future<IngredientModel?> getIngredientById(
    String userId,
    String ingredientId,
  ) async {
    _validateIngredientId(ingredientId);

    final document = await _ingredients(userId).doc(ingredientId).get();

    if (!document.exists) {
      return null;
    }

    return _mapIngredient(document);
  }

  Future<void> createIngredient(
    String userId,
    IngredientModel ingredient,
  ) async {
    _validateIngredient(userId, ingredient);

    final data = ingredient.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['version'] = 1;

    await _ingredients(userId).doc(ingredient.id).set(data);
  }

  Future<void> updateIngredient(
    String userId,
    IngredientModel ingredient, {
    required int expectedVersion,
  }) async {
    _validateIngredient(userId, ingredient);

    if (expectedVersion < 1) {
      throw ArgumentError('Invalid ingredient version.');
    }

    final data = ingredient.toMap();

    data.remove('createdAt');
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['version'] = expectedVersion + 1;

    await _ingredients(userId).doc(ingredient.id).update(data);
  }

  Future<void> deleteIngredient(String userId, String ingredientId) async {
    _validateUserId(userId);
    _validateIngredientId(ingredientId);

    await _ingredients(userId).doc(ingredientId).delete();
  }
}
