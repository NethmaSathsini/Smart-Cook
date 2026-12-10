import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe_model.dart';

class RecipeService {
  final FirebaseFirestore _firestore;

  RecipeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _defaultRecipes =>
      _firestore.collection('default_recipes');

  RecipeModel _mapDefaultRecipe(
    DocumentSnapshot<Map<String, dynamic>> document,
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

    return RecipeModel.fromMap(id: document.id, source: 'default', map: map);
  }

  Future<List<RecipeModel>> getDefaultRecipes() async {
    final snapshot = await _defaultRecipes.get();

    return List.unmodifiable(snapshot.docs.map(_mapDefaultRecipe));
  }

  Stream<List<RecipeModel>> watchDefaultRecipes() {
    return _defaultRecipes.snapshots().map(
      (snapshot) =>
          List<RecipeModel>.unmodifiable(snapshot.docs.map(_mapDefaultRecipe)),
    );
  }

  Future<RecipeModel?> getDefaultRecipeById(String recipeId) async {
    final document = await _defaultRecipes.doc(recipeId).get();

    if (!document.exists) {
      return null;
    }

    return _mapDefaultRecipe(document);
  }
}
