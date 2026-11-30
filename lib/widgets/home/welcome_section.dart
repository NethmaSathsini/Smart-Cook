import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';

class WelcomeSection extends StatelessWidget {
  final String userName;

  const WelcomeSection({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hello, $userName!', style: AppTypography.screenHeading),
        const SizedBox(height: 8),
        const Text(
          'What would you like to cook today?',
          style: AppTypography.bodyText,
        ),
      ],
    );
  }
}
