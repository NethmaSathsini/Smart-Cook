
import 'package:flutter/material.dart';
import 'core/constants/app_branding.dart';
import 'core/theme/app_theme.dart';
import 'views/theme_preview_screen.dart';

void main() {
  runApp(const SmartCookApp());
}

class SmartCookApp extends StatelessWidget {
  const SmartCookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBranding.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const ThemePreviewScreen(),
    );
  }
}
