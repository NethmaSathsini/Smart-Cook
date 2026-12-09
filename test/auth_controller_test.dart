import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/auth_controller.dart';

import 'helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService authService;
  late AuthController controller;

  setUp(() {
    authService = FakeAuthService();
    controller = AuthController(authService);
  });

  tearDown(() {
    controller.dispose();
  });

  Future<bool> login() {
    return controller.login(email: 'test@example.com', password: 'Test1234');
  }

  Future<bool> register() {
    return controller.register(
      fullName: 'Test User',
      email: 'test@example.com',
      password: 'Test1234',
    );
  }

  group('Authentication Controller Tests', () {
    test('AC01 - Initial authentication state', () {
      expect(controller.isLoading, isFalse);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.currentUser, isNull);
      expect(controller.errorMessage, isNull);
    });

    test('AC02 - Successful login', () async {
      expect(await login(), isTrue);
      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser, isNotNull);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(authService.loginCallCount, 1);
    });

    test('AC03 - Incorrect login credentials', () async {
      authService.loginErrorCode = 'invalid-credential';

      expect(await login(), isFalse);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.errorMessage, 'Incorrect email or password.');
      expect(controller.isLoading, isFalse);
    });

    test('AC04 - Invalid email error', () async {
      authService.loginErrorCode = 'invalid-email';

      expect(await login(), isFalse);
      expect(controller.errorMessage, 'Please enter a valid email address.');
    });

    test('AC05 - Network connection failure', () async {
      authService.loginErrorCode = 'network-request-failed';

      expect(await login(), isFalse);
      expect(controller.errorMessage, 'Please check your internet connection.');
      expect(controller.isLoading, isFalse);
    });

    test('AC06 - Disabled user account', () async {
      authService.loginErrorCode = 'user-disabled';

      expect(await login(), isFalse);
      expect(controller.errorMessage, 'This account has been disabled.');
    });

    test('AC07 - Too many authentication attempts', () async {
      authService.loginErrorCode = 'too-many-requests';

      expect(await login(), isFalse);
      expect(
        controller.errorMessage,
        'Too many attempts. Please try again later.',
      );
    });

    test('AC08 - Successful registration', () async {
      expect(await register(), isTrue);
      expect(authService.registerCallCount, 1);
      expect(authService.logoutCallCount, 1);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.currentUser, isNull);
      expect(controller.errorMessage, isNull);
    });

    test('AC09 - Duplicate email registration', () async {
      authService.registerErrorCode = 'email-already-in-use';

      expect(await register(), isFalse);
      expect(
        controller.errorMessage,
        'An account already exists with this email.',
      );
      expect(controller.isAuthenticated, isFalse);
    });

    test('AC10 - Weak password registration', () async {
      authService.registerErrorCode = 'weak-password';

      expect(await register(), isFalse);
      expect(controller.errorMessage, 'Please choose a stronger password.');
    });

    test('AC11 - Registration while already authenticated', () async {
      expect(await login(), isTrue);
      expect(await register(), isFalse);

      expect(
        controller.errorMessage,
        'Please log out before creating another account.',
      );

      expect(authService.registerCallCount, 0);
      expect(authService.logoutCallCount, 0);
      expect(controller.isAuthenticated, isTrue);
    });

    test('AC12 - Successful logout', () async {
      expect(await login(), isTrue);
      expect(await controller.logout(), isTrue);

      expect(controller.isAuthenticated, isFalse);
      expect(controller.currentUser, isNull);
      expect(authService.logoutCallCount, 1);
      expect(controller.errorMessage, isNull);
    });

    test('AC13 - Logout failure', () async {
      expect(await login(), isTrue);

      authService.logoutErrorCode = 'network-request-failed';

      expect(await controller.logout(), isFalse);
      expect(controller.isAuthenticated, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, 'Please check your internet connection.');
    });

    test('AC14 - Loading state notifications', () async {
      final loadingStates = <bool>[];

      controller.addListener(() {
        loadingStates.add(controller.isLoading);
      });

      final result = login();

      expect(controller.isLoading, isTrue);
      expect(await result, isTrue);
      expect(controller.isLoading, isFalse);
      expect(loadingStates, [true, false]);
    });

    test('AC15 - Prevents duplicate login requests', () async {
      final firstRequest = login();
      final secondRequest = login();

      expect(await secondRequest, isFalse);
      expect(await firstRequest, isTrue);
      expect(authService.loginCallCount, 1);
    });

    test('AC16 - Clears previous authentication error', () async {
      authService.loginErrorCode = 'invalid-credential';

      expect(await login(), isFalse);
      expect(controller.errorMessage, isNotNull);

      controller.clearError();

      expect(controller.errorMessage, isNull);
    });

    test('AC17 - Successful retry after failed login', () async {
      authService.loginErrorCode = 'invalid-credential';

      expect(await login(), isFalse);

      authService.loginErrorCode = null;

      expect(await login(), isTrue);
      expect(controller.errorMessage, isNull);
      expect(controller.isAuthenticated, isTrue);
      expect(authService.loginCallCount, 2);
    });

    test('AC18 - Unknown authentication error', () async {
      authService.loginErrorCode = 'unknown-error';

      expect(await login(), isFalse);
      expect(
        controller.errorMessage,
        'Authentication failed. Please try again.',
      );
      expect(controller.isLoading, isFalse);
    });
  });
}
