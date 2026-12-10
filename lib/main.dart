import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'core/constants/app_branding.dart';
import 'core/theme/app_theme.dart';
import 'services/auth_service.dart';
import 'views/auth/login_screen.dart';
import 'services/recipe_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const useEmulator =
      kDebugMode &&
      bool.fromEnvironment('USE_FIREBASE_EMULATOR', defaultValue: false);

  if (useEmulator) {
    await Firebase.initializeApp();

    await FirebaseAuth.instance.useAuthEmulator(
      '127.0.0.1',
      9099,
      automaticHostMapping: false,
    );

    FirebaseFirestore.instance.useFirestoreEmulator(
      '127.0.0.1',
      8080,
      automaticHostMapping: false,
    );

    debugPrint('Firebase Emulator mode enabled');
  } else {
    await Firebase.initializeApp();

    debugPrint('Cloud Firebase mode enabled');
  }

  debugPrint('Firebase initialized successfully');
  debugPrint('Firebase Project ID: ${Firebase.app().options.projectId}');

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthController(AuthService()),
      child: SmartCookApp(
        recipeService: RecipeService(),
      ),
    ),
  );
}

class SmartCookApp extends StatelessWidget {
  final RecipeService? recipeService;

  const SmartCookApp({
    super.key,
    this.recipeService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBranding.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: LoginScreen(
        recipeService: recipeService,
      ),
    );
  }
}
