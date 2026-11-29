
import 'package:flutter/material.dart';
import '../core/constants/app_branding.dart';
import '../core/theme/app_typography.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Preview'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Image.asset(
                  AppBranding.logoPath,
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                AppBranding.appName,
                style: AppTypography.appTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                AppBranding.tagline,
                style: AppTypography.bodyText,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              const Text(
                'Typography Preview',
                style: AppTypography.sectionHeading,
              ),
              const SizedBox(height: 12),
              const Text(
                'Screen Heading',
                style: AppTypography.screenHeading,
              ),
              const SizedBox(height: 8),
              const Text(
                'Card Title',
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: 8),
              const Text(
                'Discover delicious recipes using the ingredients you already have.',
                style: AppTypography.bodyText,
              ),
              const SizedBox(height: 8),
              const Text(
                'Supporting text example',
                style: AppTypography.supportingText,
              ),
              const SizedBox(height: 24),
              const Text(
                'Input Fields',
                style: AppTypography.sectionHeading,
              ),
              const SizedBox(height: 12),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'Enter your email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              const TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Buttons',
                style: AppTypography.sectionHeading,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Primary button works!'),
                    ),
                  );
                },
                child: const Text('Primary Button'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Theme Preview'),
                        content: const Text(
                          'Dialog theme is working.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                            child: const Text('Close'),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Text('Outlined Button'),
              ),
              const SizedBox(height: 12),
              const ElevatedButton(
                onPressed: null,
                child: Text('Disabled Button'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Card Preview',
                style: AppTypography.sectionHeading,
              ),
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.restaurant_menu),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vegetable Fried Rice',
                              style: AppTypography.cardTitle,
                            ),
                            SizedBox(height: 4),
                            Text(
                              '25 minutes • Easy',
                              style: AppTypography.supportingText,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.favorite_border),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
