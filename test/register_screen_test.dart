import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/constants/app_branding.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/auth/login_screen.dart';
import 'package:smart_cook/views/auth/register_screen.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/auth_controller.dart';

import 'helpers/fake_auth_service.dart';

Widget buildTestApp({FakeAuthService? authService}) {
  return ChangeNotifierProvider(
    create: (_) => AuthController(authService ?? FakeAuthService()),
    child: MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()),
  );
}

Future<void> openRegisterScreen(
  WidgetTester tester, {
  FakeAuthService? authService,
}) async {
  await tester.pumpWidget(buildTestApp(authService: authService));

  await tester.pumpAndSettle();

  final registerLink = find.widgetWithText(TextButton, 'Register');

  await tester.ensureVisible(registerLink);
  await tester.tap(registerLink);
  await tester.pumpAndSettle();
}

Future<void> enterRegisterDetails(
  WidgetTester tester, {
  String name = 'Test User',
  String email = 'test@example.com',
  String password = 'Test1234',
  String confirmPassword = 'Test1234',
}) async {
  final fields = find.byType(TextFormField);

  final values = [name, email, password, confirmPassword];

  for (var i = 0; i < values.length; i++) {
    await tester.ensureVisible(fields.at(i));
    await tester.enterText(fields.at(i), values[i]);
    await tester.pumpAndSettle();
  }
}

Future<void> pressRegister(WidgetTester tester) async {
  final registerButton = find.widgetWithText(ElevatedButton, 'Register');

  await tester.ensureVisible(registerButton);
  await tester.tap(registerButton);
  await tester.pumpAndSettle();
}

Finder passwordEditable(int index) {
  return find.descendant(
    of: find.byType(TextFormField).at(index),
    matching: find.byType(EditableText),
  );
}

Finder passwordVisibilityButton(int index) {
  return find.descendant(
    of: find.byType(TextFormField).at(index),
    matching: find.byType(IconButton),
  );
}

void main() {
  group('Register Screen Tests', () {
    testWidgets('WT11.1 - Initial Register Screen display', (tester) async {
      await openRegisterScreen(tester);

      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text(AppBranding.appName), findsOneWidget);
      expect(find.text(AppBranding.tagline), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Register'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Login'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT11.2 - Empty form validation', (tester) async {
      await openRegisterScreen(tester);
      await pressRegister(tester);

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT11.3 - Whitespace-only name validation', (tester) async {
      await openRegisterScreen(tester);
      await enterRegisterDetails(tester, name: '   ');
      await pressRegister(tester);

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT11.4 - Invalid email validation', (tester) async {
      await openRegisterScreen(tester);
      await enterRegisterDetails(tester, email: 'invalidemail');
      await pressRegister(tester);

      expect(find.text('Please enter a valid email address'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT11.5 - Short password validation', (tester) async {
      await openRegisterScreen(tester);

      await enterRegisterDetails(
        tester,
        password: '12345',
        confirmPassword: '12345',
      );

      await pressRegister(tester);

      expect(
        find.text('Password must contain at least 8 characters'),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT11.6 - Empty confirm password validation', (tester) async {
      await openRegisterScreen(tester);

      await enterRegisterDetails(tester, confirmPassword: '');

      await pressRegister(tester);

      expect(find.text('Please confirm your password'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT11.7 - Password mismatch validation', (tester) async {
      await openRegisterScreen(tester);

      await enterRegisterDetails(tester, confirmPassword: 'Different123');

      await pressRegister(tester);

      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT11.8 - Successful registration returns to Login Screen', (
      tester,
    ) async {
      final authService = FakeAuthService();

      await openRegisterScreen(tester, authService: authService);

      await enterRegisterDetails(tester);
      await pressRegister(tester);

      expect(authService.registerCallCount, 1);
      expect(authService.logoutCallCount, 1);
      expect(authService.currentUser, isNull);

      expect(
        find.text('Registration successful. Please log in.'),
        findsOneWidget,
      );

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegisterScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT11.9 - Password visibility toggle', (tester) async {
      await openRegisterScreen(tester);

      final field = find.byType(TextFormField).at(2);
      final editable = passwordEditable(2);
      final visibilityButton = passwordVisibilityButton(2);

      await tester.ensureVisible(field);
      await tester.enterText(field, 'Test1234');
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editable).obscureText, isTrue);

      await tester.ensureVisible(visibilityButton);
      await tester.tap(visibilityButton);
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editable).obscureText, isFalse);

      expect(tester.widget<EditableText>(editable).controller.text, 'Test1234');

      await tester.tap(visibilityButton);
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editable).obscureText, isTrue);
    });

    testWidgets('WT11.10 - Confirm password visibility toggle', (tester) async {
      await openRegisterScreen(tester);

      final field = find.byType(TextFormField).at(3);
      final editable = passwordEditable(3);
      final visibilityButton = passwordVisibilityButton(3);

      await tester.ensureVisible(field);
      await tester.enterText(field, 'Test1234');
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editable).obscureText, isTrue);

      await tester.ensureVisible(visibilityButton);
      await tester.tap(visibilityButton);
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editable).obscureText, isFalse);

      expect(tester.widget<EditableText>(editable).controller.text, 'Test1234');

      expect(
        tester.widget<EditableText>(passwordEditable(2)).obscureText,
        isTrue,
      );

      await tester.tap(visibilityButton);
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editable).obscureText, isTrue);
    });

    testWidgets('WT11.11 - Login link navigation', (tester) async {
      await openRegisterScreen(tester);

      final loginLink = find.widgetWithText(TextButton, 'Login');

      await tester.ensureVisible(loginLink);
      await tester.tap(loginLink);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegisterScreen), findsNothing);
    });

    testWidgets('WT11.12 - Back arrow navigation', (tester) async {
      await openRegisterScreen(tester);

      await tester.tap(find.byTooltip('Back to login'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegisterScreen), findsNothing);
    });

    testWidgets('WT11.13 - Small screen layout and scrolling', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await openRegisterScreen(tester);

      expect(find.byType(SingleChildScrollView), findsOneWidget);

      final registerButton = find.widgetWithText(ElevatedButton, 'Register');

      await tester.ensureVisible(registerButton);
      await tester.pumpAndSettle();

      expect(registerButton.hitTestable(), findsOneWidget);

      final loginLink = find.widgetWithText(TextButton, 'Login');

      await tester.ensureVisible(loginLink);
      await tester.pumpAndSettle();

      expect(loginLink.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT11.14 - System back navigation', (tester) async {
      await openRegisterScreen(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegisterScreen), findsNothing);
    });
  });
}
