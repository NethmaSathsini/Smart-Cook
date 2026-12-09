import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/auth_controller.dart';
import 'package:smart_cook/main.dart';
import 'package:smart_cook/core/constants/app_branding.dart';
import 'package:smart_cook/core/constants/app_colors.dart';
import 'package:smart_cook/core/theme/app_typography.dart';
import 'package:smart_cook/views/auth/login_screen.dart';

import 'helpers/fake_auth_service.dart';

Widget buildTestApp() {
  return ChangeNotifierProvider(
    create: (_) => AuthController(FakeAuthService()),
    child: const SmartCookApp(),
  );
}

void main() {
  testWidgets('Smart Cook application launches successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text(AppBranding.appName), findsOneWidget);
    expect(find.text(AppBranding.tagline), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Smart Cook application applies the global theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(materialApp.title, AppBranding.appName);
    expect(materialApp.debugShowCheckedModeBanner, isFalse);
    expect(materialApp.theme?.colorScheme.primary, AppColors.primary);
    expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.background);
    expect(
      materialApp.theme?.textTheme.bodyMedium?.fontFamily,
      AppTypography.fontFamily,
    );
    expect(tester.takeException(), isNull);
  });
}
