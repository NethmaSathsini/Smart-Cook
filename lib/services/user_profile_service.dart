import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile_model.dart';

class UserProfileService {
  final FirebaseFirestore _firestore;

  UserProfileService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> createUserProfile({
    required String uid,
    required String fullName,
    required String email,
  }) async {
    final reference = _users.doc(uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (snapshot.exists) {
        return;
      }

      transaction.set(reference, {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<UserProfileModel?> getUserProfile(
    String uid, {
    bool serverOnly = false,
  }) async {
    final snapshot = await _users
        .doc(uid)
        .get(
          GetOptions(
            source: serverOnly ? Source.server : Source.serverAndCache,
          ),
        );

    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      return null;
    }

    return UserProfileModel.fromMap(
      uid: snapshot.id,
      map: {
        ...data,
        'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
        'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate(),
      },
    );
  }

  Future<void> updateUserProfile({
    required String uid,
    required String fullName,
  }) async {
    await _users.doc(uid).update({
      'fullName': fullName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
