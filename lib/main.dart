import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/connectivity_controller.dart';
import 'controllers/sync_controller.dart';
import 'services/auth_service.dart';
import 'services/recipe_service.dart';
import 'views/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const useEmulator =
      kDebugMode &&
      bool.fromEnvironment('USE_FIREBASE_EMULATOR', defaultValue: false);
  await Firebase.initializeApp();
  final firestore = FirebaseFirestore.instance;
  firestore.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: 100 * 1024 * 1024,
  );
  if (useEmulator) {
    await FirebaseAuth.instance.useAuthEmulator(
      '127.0.0.1',
      9099,
      automaticHostMapping: false,
    );
    firestore.useFirestoreEmulator(
      '127.0.0.1',
      8080,
      automaticHostMapping: false,
    );
    debugPrint('Firebase Emulator mode enabled');
  } else {
    debugPrint('Cloud Firebase mode enabled');
  }
  debugPrint('Firebase initialized successfully');
  debugPrint('Firebase Project ID: ${Firebase.app().options.projectId}');
  debugPrint('Firestore offline persistence enabled');
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController(AuthService())),
        ChangeNotifierProvider(create: (_) => ConnectivityController()),
        ChangeNotifierProvider(create: (_) => SyncController()),
      ],
      child: SmartCookApp(recipeService: RecipeService()),
    ),
  );
}

class SmartCookApp extends StatelessWidget {
  final RecipeService? recipeService;
  const SmartCookApp({super.key, this.recipeService});
  @override
  Widget build(BuildContext context) {
    return AuthGate(recipeService: recipeService);
  }
}
