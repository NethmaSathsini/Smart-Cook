import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../core/constants/app_branding.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/password_field.dart';
import '../../widgets/common/primary_button.dart';
import '../navigation/main_navigation_screen.dart';
import 'register_screen.dart';
import '../../services/recipe_service.dart';

class LoginScreen extends StatefulWidget {
  final RecipeService? recipeService;
  final bool managedNavigation;

  const LoginScreen({
    super.key,
    this.recipeService,
    this.managedNavigation = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email is required';
    }

    final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    if (!emailPattern.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    return null;
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    final authController = context.read<AuthController>();

    if (authController.isLoading) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final success = await authController.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      if (widget.managedNavigation) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) =>
              MainNavigationScreen(recipeService: widget.recipeService),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authController.errorMessage ?? 'Login failed. Please try again.',
          ),
        ),
      );
    }
  }

  void _handleRegister() {
    if (context.read<AuthController>().isLoading) {
      return;
    }

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const RegisterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;

    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Image.asset(
                            AppBranding.logoPath,
                            width: 100,
                            height: 100,
                            fit: BoxFit.contain,
                            semanticLabel: 'Smart Cook logo',
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          AppBranding.appName,
                          style: AppTypography.appTitle,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          AppBranding.tagline,
                          style: AppTypography.supportingText,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 40),
                        const Text(
                          'Welcome Back!',
                          style: AppTypography.screenHeading,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Sign in to continue your cooking journey.',
                          style: AppTypography.bodyText,
                        ),
                        const SizedBox(height: 28),
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email',
                          hintText: 'Enter your email',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 16),
                        PasswordField(
                          controller: _passwordController,
                          hintText: 'Enter your password',
                          validator: _validatePassword,
                        ),
                        const SizedBox(height: 24),
                        PrimaryButton(
                          text: 'Login',
                          onPressed: isLoading ? null : _handleLogin,
                          isLoading: isLoading,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              "Don't have an account?",
                              style: AppTypography.supportingText,
                            ),
                            TextButton(
                              onPressed: isLoading ? null : _handleRegister,
                              child: Text(
                                'Register',
                                style: AppTypography.bodyText.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
