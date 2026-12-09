import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/services/auth_service.dart';
import 'package:smart_cook/models/user_profile_model.dart';

class FakeAuthUser extends Fake implements User {
  @override
  String get uid => 'test_user_id';

  @override
  String? get email => 'test@example.com';

  @override
  String? get displayName => 'Test User';
}

class FakeAuthCredential extends Fake implements UserCredential {
  @override
  final User? user;

  FakeAuthCredential(this.user);
}

class FakeAuthService implements AuthService {
  User? _currentUser;

  String? loginErrorCode;
  String? registerErrorCode;
  String? logoutErrorCode;

  int loginCallCount = 0;
  int registerCallCount = 0;
  int logoutCallCount = 0;

  @override
  User? get currentUser => _currentUser;

  @override
  UserProfileModel? get currentProfile {
    final user = _currentUser;

    if (user == null) {
      return null;
    }

    return UserProfileModel(
      uid: user.uid,
      fullName: user.displayName!,
      email: user.email!,
    );
  }

  @override
  Stream<User?> get authStateChanges => Stream.value(_currentUser);

  @override
  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    registerCallCount++;

    if (registerErrorCode != null) {
      throw FirebaseAuthException(code: registerErrorCode!);
    }

    _currentUser = FakeAuthUser();

    return FakeAuthCredential(_currentUser);
  }

  @override
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    loginCallCount++;

    if (loginErrorCode != null) {
      throw FirebaseAuthException(code: loginErrorCode!);
    }

    _currentUser = FakeAuthUser();

    return FakeAuthCredential(_currentUser);
  }

  @override
  Future<void> logout() async {
    logoutCallCount++;

    if (logoutErrorCode != null) {
      throw FirebaseAuthException(code: logoutErrorCode!);
    }

    _currentUser = null;
  }
}
