import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/constants/app_branding.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/auth/login_screen.dart';
import 'package:smart_cook/views/auth/register_screen.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/auth_controller.dart';
import 'package:smart_cook/views/navigation/main_navigation_screen.dart';

import 'helpers/fake_auth_service.dart';

Widget buildTestApp({FakeAuthService? authService}) {
  return ChangeNotifierProvider(
    create: (_) => AuthController(authService ?? FakeAuthService()),
    child: MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()),
  );
}

Future<void> enterLoginDetails(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  final fields = find.byType(TextFormField);

  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
}

Future<void> pressLogin(WidgetTester tester) async {
  final loginButton = find.widgetWithText(ElevatedButton, 'Login');

  await tester.ensureVisible(loginButton);
  await tester.tap(loginButton);
  await tester.pumpAndSettle();
}

void main() {
  group('Login Screen Tests', () {
    testWidgets('WT10.1 - Displays login screen correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(AppBranding.appName), findsOneWidget);
      expect(find.text(AppBranding.tagline), findsOneWidget);
      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT10.2 - Validates empty email and password', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());

      await pressLogin(tester);

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT10.3 - Validates invalid email address', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());

      await enterLoginDetails(tester, email: 'test123', password: 'Test1234');

      await pressLogin(tester);

      expect(find.text('Please enter a valid email address'), findsOneWidget);
      expect(find.text('Password is required'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT10.4 - Validates empty password', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());

      await enterLoginDetails(tester, email: 'test@example.com', password: '');

      await pressLogin(tester);

      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Email is required'), findsNothing);
      expect(find.text('Please enter a valid email address'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('WT10.5 - Successful login opens Home Screen', (
      WidgetTester tester,
    ) async {
      final authService = FakeAuthService();

      await tester.pumpWidget(buildTestApp(authService: authService));

      await enterLoginDetails(
        tester,
        email: 'test@example.com',
        password: 'Test1234',
      );

      await pressLogin(tester);

      expect(authService.loginCallCount, 1);
      expect(authService.currentUser, isNotNull);
      expect(find.byType(MainNavigationScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT10.6 - Toggles password visibility', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());

      final passwordField = find.byType(TextFormField).at(1);
      final editablePassword = find.descendant(
        of: passwordField,
        matching: find.byType(EditableText),
      );

      await tester.enterText(passwordField, 'Test1234');

      expect(tester.widget<EditableText>(editablePassword).obscureText, isTrue);

      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<EditableText>(editablePassword).obscureText,
        isFalse,
      );

      await tester.tap(find.byTooltip('Hide password'));
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(editablePassword).obscureText, isTrue);

      expect(
        tester.widget<EditableText>(editablePassword).controller.text,
        'Test1234',
      );
    });

    testWidgets('WT10.7 - Register link opens Register Screen', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final registerLink = find.widgetWithText(TextButton, 'Register');

      await tester.ensureVisible(registerLink);
      await tester.tap(registerLink);
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT10.8 - Supports small screen layout', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(tester.takeException(), isNull);

      final loginButton = find.widgetWithText(ElevatedButton, 'Login');

      await tester.ensureVisible(loginButton);
      await tester.pumpAndSettle();

      expect(loginButton.hitTestable(), findsOneWidget);

      final registerButton = find.widgetWithText(TextButton, 'Register');

      await tester.ensureVisible(registerButton);
      await tester.pumpAndSettle();

      expect(registerButton.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
