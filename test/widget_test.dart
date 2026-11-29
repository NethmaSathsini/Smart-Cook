
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/main.dart';
import 'package:smart_cook/core/constants/app_branding.dart';
import 'package:smart_cook/core/constants/app_colors.dart';
import 'package:smart_cook/core/theme/app_typography.dart';
import 'package:smart_cook/views/theme_preview_screen.dart';

void main() {
  testWidgets('Smart Cook application launches successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCookApp());
    await tester.pumpAndSettle();

    expect(find.byType(ThemePreviewScreen), findsOneWidget);
    expect(find.text(AppBranding.appName), findsOneWidget);
    expect(find.text(AppBranding.tagline), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Smart Cook application applies the global theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCookApp());

    final materialApp = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(materialApp.title, AppBranding.appName);
    expect(materialApp.debugShowCheckedModeBanner, isFalse);
    expect(
      materialApp.theme?.colorScheme.primary,
      AppColors.primary,
    );
    expect(
      materialApp.theme?.scaffoldBackgroundColor,
      AppColors.background,
    );
    expect(
      materialApp.theme?.textTheme.bodyMedium?.fontFamily,
      AppTypography.fontFamily,
    );
  });
}
