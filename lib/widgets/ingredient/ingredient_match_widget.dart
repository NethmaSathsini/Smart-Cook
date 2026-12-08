import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class IngredientMatchWidget extends StatelessWidget {
  final List<String> matchedIngredients;
  final List<String> missingIngredients;

  const IngredientMatchWidget({
    super.key,
    required this.matchedIngredients,
    required this.missingIngredients,
  });

  int get totalIngredients =>
      matchedIngredients.length + missingIngredients.length;

  double get matchRatio => totalIngredients == 0
      ? 0.0
      : matchedIngredients.length / totalIngredients;

  int get matchPercentage => totalIngredients == 0
      ? 0
      : (matchedIngredients.length * 100) ~/ totalIngredients;

  Color get matchColor {
    if (matchPercentage >= 80) {
      return AppColors.success;
    }

    if (matchPercentage >= 50) {
      return const Color(0xFF946200);
    }

    return AppColors.error;
  }

  Widget _buildIngredientChip(String ingredient, bool isAvailable) {
    final color = isAvailable ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAvailable ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              ingredient,
              style: AppTypography.supportingText.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientSection({
    required String title,
    required List<String> ingredients,
    required bool isAvailable,
    required String emptyMessage,
  }) {
    final color = isAvailable ? AppColors.success : AppColors.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title (${ingredients.length})',
          style: AppTypography.cardTitle.copyWith(color: color),
        ),
        const SizedBox(height: 12),
        if (ingredients.isEmpty)
          Text(emptyMessage, style: AppTypography.supportingText)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ingredients
                .map(
                  (ingredient) => _buildIngredientChip(ingredient, isAvailable),
                )
                .toList(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final percentage = matchPercentage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ingredient Match', style: AppTypography.sectionHeading),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$percentage% Match',
                        style: AppTypography.appTitle.copyWith(
                          color: matchColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${matchedIngredients.length} of '
                        '$totalIngredients ingredient types available',
                        style: AppTypography.supportingText,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: matchRatio,
                          strokeWidth: 7,
                          backgroundColor: AppColors.divider,
                          color: matchColor,
                          semanticsLabel: 'Ingredient match',
                          semanticsValue: '$percentage%',
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: AppTypography.cardTitle.copyWith(
                          color: matchColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: matchRatio,
                minHeight: 8,
                backgroundColor: AppColors.divider,
                color: matchColor,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildIngredientSection(
              title: 'Available Ingredients',
              ingredients: matchedIngredients,
              isAvailable: true,
              emptyMessage: 'No matching ingredients.',
            ),
            const SizedBox(height: 20),
            _buildIngredientSection(
              title: 'Missing Ingredients',
              ingredients: missingIngredients,
              isAvailable: false,
              emptyMessage: totalIngredients == 0
                  ? 'No required ingredients specified.'
                  : 'All required ingredient types are available!',
            ),
            const SizedBox(height: 16),
            const Text(
              'Matching is based on ingredient types, not quantities.',
              style: AppTypography.supportingText,
            ),
          ],
        ),
      ),
    );
  }
}
