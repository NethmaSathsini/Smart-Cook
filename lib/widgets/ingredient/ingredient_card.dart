import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/ingredient_model.dart';

class IngredientCard extends StatelessWidget {
  final IngredientModel ingredient;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const IngredientCard({
    super.key,
    required this.ingredient,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatQuantity(double quantity) {
    if (quantity > 0 && quantity < 0.01) {
      return '<0.01';
    }

    return quantity.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _formatUnit() {
    final unit = ingredient.unit;

    if (ingredient.quantity <= 1) {
      return unit;
    }

    const pluralUnits = {
      'cup': 'cups',
      'piece': 'pieces',
      'pinch': 'pinches',
      'clove': 'cloves',
      'slice': 'slices',
    };

    return pluralUnits[unit] ?? unit;
  }

  Widget _buildIngredientIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.eco_outlined, color: AppColors.primary, size: 26),
    );
  }

  Widget _buildIngredientDetails(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ingredient.name, style: textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          '${_formatQuantity(ingredient.quantity)} ${_formatUnit()}',
          style: textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onEdit,
          tooltip: 'Edit ingredient',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
        ),
        IconButton(
          onPressed: onDelete,
          tooltip: 'Delete ingredient',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.delete_outline, color: AppColors.error),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

            final useVerticalLayout =
                constraints.maxWidth < 280 || textScale > 1.3;

            if (useVerticalLayout) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildIngredientIcon(),
                      const SizedBox(width: 12),
                      Expanded(child: _buildIngredientDetails(context)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildActions(),
                  ),
                ],
              );
            }

            return Row(
              children: [
                _buildIngredientIcon(),
                const SizedBox(width: 12),
                Expanded(child: _buildIngredientDetails(context)),
                const SizedBox(width: 8),
                _buildActions(),
              ],
            );
          },
        ),
      ),
    );
  }
}
