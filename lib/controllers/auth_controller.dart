import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../models/user_profile_model.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;

  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  AuthController(this._authService);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  User? get currentUser => _authService.currentUser;

  UserProfileModel? get currentProfile => _authService.currentProfile;

  bool get isAuthenticated => currentUser != null;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      if (_authService.currentUser != null) {
        throw FirebaseAuthException(code: 'already-authenticated');
      }

      try {
        await _authService.register(
          fullName: fullName,
          email: email,
          password: password,
        );
      } finally {
        if (_authService.currentUser != null) {
          await _authService.logout();
        }
      }
    });
  }

  Future<bool> login({required String email, required String password}) async {
    return _execute(() async {
      await _authService.login(email: email, password: password);
    });
  }

  Future<bool> logout() async {
    return _execute(() async {
      await _authService.logout();
    });
  }

  Future<bool> _execute(Future<void> Function() operation) async {
    if (_isLoading || _isDisposed) {
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      await operation();
      return true;
    } on FirebaseAuthException catch (error) {
      _errorMessage = _getErrorMessage(error.code);
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'invalid-full-name':
        return 'Please enter a valid full name of up to 100 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'user-not-found':
      case 'wrong-password':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'network-request-failed':
        return 'Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This authentication method is unavailable.';
      case 'already-authenticated':
        return 'Please log out before creating another account.';
      case 'requires-recent-login':
        return 'Please log in again to continue.';
      case 'profile-update-failed':
        return 'Account created, but profile setup failed. Please log in to continue.';
      case 'profile-load-failed':
        return 'Unable to load your profile. Please try again.';
      case 'profile-details-missing':
        return 'Your profile details are incomplete. Please contact support.';
      case 'session-cleanup-failed':
        return 'Unable to reset your session. Please log out and try again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
