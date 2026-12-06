import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_ingredient_model.dart';

class RecipeIngredientsList extends StatelessWidget {
  final List<RecipeIngredientModel> ingredients;

  const RecipeIngredientsList({super.key, required this.ingredients});

  String _formatQuantity(double quantity) {
    final formatted = quantity
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');

    if (quantity > 0 && formatted == '0') {
      return '<0.01';
    }

    return formatted;
  }

  Widget _buildIngredient(RecipeIngredientModel ingredient) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(ingredient.name, style: AppTypography.bodyText),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              '${_formatQuantity(ingredient.quantity)} '
              '${ingredient.unit}',
              textAlign: TextAlign.end,
              style: AppTypography.bodyText.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Ingredients', style: AppTypography.sectionHeading),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ingredients.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No ingredients available.',
                      style: AppTypography.supportingText,
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < ingredients.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, color: AppColors.divider),
                        _buildIngredient(ingredients[i]),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
