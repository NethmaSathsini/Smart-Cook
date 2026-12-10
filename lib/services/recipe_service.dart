import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe_model.dart';

class RecipeService {
  final FirebaseFirestore _firestore;

  RecipeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _defaultRecipes =>
      _firestore.collection('default_recipes');

  CollectionReference<Map<String, dynamic>> _personalRecipes(String userId) {
    _validateUserId(userId);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('personal_recipes');
  }

  void _validateUserId(String userId) {
    if (userId.trim().isEmpty || userId.contains('/')) {
      throw ArgumentError('Invalid user ID.');
    }
  }

  void _validateRecipeId(String recipeId) {
    if (recipeId.trim().isEmpty || recipeId.contains('/')) {
      throw ArgumentError('Invalid recipe ID.');
    }
  }

  void _validatePersonalRecipe(String userId, RecipeModel recipe) {
    _validateUserId(userId);
    _validateRecipeId(recipe.id);

    if (!recipe.isPersonal || recipe.ownerId != userId) {
      throw ArgumentError('Invalid personal recipe owner.');
    }

    if (recipe.name.trim().isEmpty ||
        recipe.name.length > 100 ||
        recipe.description.length > 500 ||
        recipe.prepTime < 0 ||
        recipe.cookTime < 0 ||
        recipe.servings < 1 ||
        recipe.servings > 12 ||
        recipe.ingredients.isEmpty ||
        recipe.instructions.isEmpty ||
        recipe.version < 1) {
      throw ArgumentError('Invalid recipe details.');
    }

    if (recipe.ingredients.any(
      (ingredient) =>
          ingredient.name.trim().isEmpty ||
          ingredient.normalizedName.trim().isEmpty ||
          !ingredient.quantity.isFinite ||
          ingredient.quantity <= 0 ||
          ingredient.unit.trim().isEmpty,
    )) {
      throw ArgumentError('Invalid recipe ingredients.');
    }

    if (recipe.instructions.any((instruction) => instruction.trim().isEmpty)) {
      throw ArgumentError('Invalid recipe instructions.');
    }
  }

  RecipeModel _mapRecipe(
    DocumentSnapshot<Map<String, dynamic>> document,
    String source,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError('Recipe data is missing.');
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

    return RecipeModel.fromMap(id: document.id, source: source, map: map);
  }

  Future<List<RecipeModel>> getDefaultRecipes() async {
    final snapshot = await _defaultRecipes.get();

    return List<RecipeModel>.unmodifiable(
      snapshot.docs.map((document) => _mapRecipe(document, 'default')),
    );
  }

  Stream<List<RecipeModel>> watchDefaultRecipes() {
    return _defaultRecipes.snapshots().map(
      (snapshot) => List<RecipeModel>.unmodifiable(
        snapshot.docs.map((document) => _mapRecipe(document, 'default')),
      ),
    );
  }

  Future<RecipeModel?> getDefaultRecipeById(String recipeId) async {
    final document = await _defaultRecipes.doc(recipeId).get();

    if (!document.exists) {
      return null;
    }

    return _mapRecipe(document, 'default');
  }

  String generatePersonalRecipeId(String userId) {
    return _personalRecipes(userId).doc().id;
  }

  Future<List<RecipeModel>> getPersonalRecipes(String userId) async {
    final snapshot = await _personalRecipes(userId).get();

    return List<RecipeModel>.unmodifiable(
      snapshot.docs.map((document) => _mapRecipe(document, 'personal')),
    );
  }

  Stream<List<RecipeModel>> watchPersonalRecipes(String userId) {
    return _personalRecipes(userId).snapshots().map(
      (snapshot) => List<RecipeModel>.unmodifiable(
        snapshot.docs.map((document) => _mapRecipe(document, 'personal')),
      ),
    );
  }

  Future<RecipeModel?> getPersonalRecipeById(
    String userId,
    String recipeId,
  ) async {
    _validateRecipeId(recipeId);

    final document = await _personalRecipes(userId).doc(recipeId).get();

    if (!document.exists) {
      return null;
    }

    return _mapRecipe(document, 'personal');
  }

  Future<void> createPersonalRecipe(String userId, RecipeModel recipe) async {
    _validatePersonalRecipe(userId, recipe);

    final data = recipe.toMap();

    data['ownerId'] = userId;
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['version'] = 1;

    await _personalRecipes(userId).doc(recipe.id).set(data);
  }

  Future<void> updatePersonalRecipe(
    String userId,
    RecipeModel recipe, {
    required int expectedVersion,
  }) async {
    _validatePersonalRecipe(userId, recipe);

    if (expectedVersion < 1) {
      throw ArgumentError('Invalid recipe version.');
    }

    final data = recipe.toMap();

    data.remove('createdAt');
    data.remove('ownerId');
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['version'] = expectedVersion + 1;

    await _personalRecipes(userId).doc(recipe.id).update(data);
  }

  Future<void> deletePersonalRecipe(String userId, String recipeId) async {
    _validateUserId(userId);
    _validateRecipeId(recipeId);

    final recipeReference = _personalRecipes(userId).doc(recipeId);

    final favouriteReference = _firestore
        .collection('users')
        .doc(userId)
        .collection('favourites')
        .doc('personal_$recipeId');

    final batch = _firestore.batch();

    batch.delete(recipeReference);
    batch.delete(favouriteReference);

    await batch.commit();
  }
}
