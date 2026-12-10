import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../core/constants/app_branding.dart';
import '../../core/theme/app_theme.dart';
import '../../services/recipe_service.dart';
import '../navigation/main_navigation_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  final RecipeService? recipeService;

  const AuthGate({super.key, this.recipeService});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _authChanges;
  String? _activeUid;

  @override
  void initState() {
    super.initState();
    _authChanges = context.read<AuthController>().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AuthController>();

    return StreamBuilder<User?>(
      stream: _authChanges,
      builder: (context, snapshot) {
        final initializing =
            snapshot.connectionState == ConnectionState.waiting;
        if (!initializing && !controller.isLoading) {
          _activeUid = controller.currentUser?.uid;
        }

        return MaterialApp(
          key: ValueKey(_activeUid),
          title: AppBranding.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: initializing
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : _activeUid == null
              ? LoginScreen(
                  recipeService: widget.recipeService,
                  managedNavigation: true,
                )
              : MainNavigationScreen(recipeService: widget.recipeService),
        );
      },
    );
  }
}
