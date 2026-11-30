import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class RecommendationBanner extends StatelessWidget {
  final VoidCallback onPressed;

  const RecommendationBanner({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.soup_kitchen_outlined,
            color: AppColors.onPrimary,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            "What's in your kitchen?",
            style: AppTypography.sectionHeading.copyWith(
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Discover delicious recipes using the ingredients you already have.',
            style: AppTypography.bodyText.copyWith(color: AppColors.onPrimary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.search),
              label: const Text(
                'Find Matching Recipes',
                textAlign: TextAlign.center,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
