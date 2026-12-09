import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'core/constants/app_branding.dart';
import 'core/theme/app_theme.dart';
import 'services/auth_service.dart';
import 'views/auth/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  debugPrint('Firebase initialized successfully');
  debugPrint('Firebase Project ID: ${Firebase.app().options.projectId}');

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthController(AuthService()),
      child: const SmartCookApp(),
    ),
  );
}

class SmartCookApp extends StatelessWidget {
  const SmartCookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBranding.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
