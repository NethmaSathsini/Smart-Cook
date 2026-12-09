import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile_model.dart';
import 'user_profile_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth;
  final UserProfileService _userProfileService;

  UserProfileModel? _currentProfile;

  AuthService({
    FirebaseAuth? firebaseAuth,
    UserProfileService? userProfileService,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _userProfileService = userProfileService ?? UserProfileService();

  User? get currentUser => _firebaseAuth.currentUser;

  UserProfileModel? get currentProfile => _currentProfile;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final name = fullName.trim();

    if (name.isEmpty || name.length > 100) {
      throw FirebaseAuthException(code: 'invalid-full-name');
    }

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final user = credential.user!;

      await user.updateDisplayName(name);

      await _userProfileService.createUserProfile(
        uid: user.uid,
        fullName: name,
        email: user.email!,
      );
    } catch (_) {
      throw FirebaseAuthException(code: 'profile-update-failed');
    }

    return credential;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    _currentProfile = null;

    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final user = credential.user!;

      var profile = await _userProfileService.getUserProfile(
        user.uid,
        serverOnly: true,
      );

      if (profile == null) {
        final name = user.displayName?.trim() ?? '';
        final userEmail = user.email;

        if (name.isEmpty || name.length > 100 || userEmail == null) {
          throw FirebaseAuthException(code: 'profile-details-missing');
        }

        await _userProfileService.createUserProfile(
          uid: user.uid,
          fullName: name,
          email: userEmail,
        );

        profile = await _userProfileService.getUserProfile(
          user.uid,
          serverOnly: true,
        );
      }

      if (profile == null) {
        throw FirebaseAuthException(code: 'profile-load-failed');
      }

      _currentProfile = profile;

      return credential;
    } catch (error) {
      _currentProfile = null;

      try {
        await _firebaseAuth.signOut();
      } catch (_) {
        throw FirebaseAuthException(code: 'session-cleanup-failed');
      }

      if (error is FirebaseAuthException) {
        rethrow;
      }

      throw FirebaseAuthException(code: 'profile-load-failed');
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _currentProfile = null;
  }
}
