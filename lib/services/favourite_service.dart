import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/favourite_model.dart';

class FavouriteService {
  final FirebaseFirestore _firestore;

  FavouriteService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _favourites(String userId) {
    _validateUserId(userId);

    return _firestore.collection('users').doc(userId).collection('favourites');
  }

  void _validateUserId(String userId) {
    if (userId.trim().isEmpty || userId.contains('/')) {
      throw ArgumentError('Invalid user ID.');
    }
  }

  void _validateRecipeReference({
    required String recipeId,
    required String recipeSource,
  }) {
    if (recipeId.trim().isEmpty || recipeId.contains('/')) {
      throw ArgumentError('Invalid recipe ID.');
    }

    if (recipeSource != 'default' && recipeSource != 'personal') {
      throw ArgumentError('Invalid recipe source.');
    }
  }

  FavouriteModel _mapFavourite(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError('Favourite data is missing.');
    }

    final map = Map<String, dynamic>.from(data);

    final createdAt = map['createdAt'];

    if (createdAt is Timestamp) {
      map['createdAt'] = createdAt.toDate();
    }

    final favourite = FavouriteModel.fromMap(map);

    _validateRecipeReference(
      recipeId: favourite.recipeId,
      recipeSource: favourite.recipeSource,
    );

    if (document.id != favourite.id) {
      throw StateError('Invalid favourite document ID.');
    }

    return favourite;
  }

  Future<List<FavouriteModel>> getFavourites(String userId) async {
    final snapshot = await _favourites(userId).get();

    return List<FavouriteModel>.unmodifiable(snapshot.docs.map(_mapFavourite));
  }

  Stream<List<FavouriteModel>> watchFavourites(String userId) {
    return _favourites(userId).snapshots().map(
      (snapshot) =>
          List<FavouriteModel>.unmodifiable(snapshot.docs.map(_mapFavourite)),
    );
  }

  Future<FavouriteModel?> getFavourite({
    required String userId,
    required String recipeId,
    required String recipeSource,
  }) async {
    _validateRecipeReference(recipeId: recipeId, recipeSource: recipeSource);

    final favouriteId = FavouriteModel.generateId(
      recipeId: recipeId,
      recipeSource: recipeSource,
    );

    final document = await _favourites(userId).doc(favouriteId).get();

    if (!document.exists) {
      return null;
    }

    return _mapFavourite(document);
  }

  Future<bool> isFavourite({
    required String userId,
    required String recipeId,
    required String recipeSource,
  }) async {
    final favourite = await getFavourite(
      userId: userId,
      recipeId: recipeId,
      recipeSource: recipeSource,
    );

    return favourite != null;
  }

  Future<void> addFavourite(String userId, FavouriteModel favourite) async {
    _validateRecipeReference(
      recipeId: favourite.recipeId,
      recipeSource: favourite.recipeSource,
    );

    final reference = _favourites(userId).doc(favourite.id);

    final data = favourite.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();

    await _firestore.runTransaction<void>((transaction) async {
      final document = await transaction.get(reference);

      if (document.exists) {
        return;
      }

      transaction.set(reference, data);
    });
  }

  Future<void> queueFavourite(String userId, FavouriteModel favourite) async {
    _validateRecipeReference(
      recipeId: favourite.recipeId,
      recipeSource: favourite.recipeSource,
    );
    final data = favourite.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    await _favourites(userId).doc(favourite.id).set(data);
  }

  Future<void> removeFavourite({
    required String userId,
    required String recipeId,
    required String recipeSource,
  }) async {
    _validateRecipeReference(recipeId: recipeId, recipeSource: recipeSource);

    final favouriteId = FavouriteModel.generateId(
      recipeId: recipeId,
      recipeSource: recipeSource,
    );

    await _favourites(userId).doc(favouriteId).delete();
  }
}
