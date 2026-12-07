import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class ServingSizeSelector extends StatelessWidget {
  final int servings;
  final ValueChanged<int> onChanged;
  final String description;

  static const int minServings = 1;
  static const int maxServings = 12;

  const ServingSizeSelector({
    super.key,
    required this.servings,
    required this.onChanged,
    this.description =
        'Adjust the serving size to update ingredient quantities.',
  }) : assert(servings >= minServings && servings <= maxServings);

  Widget _buildButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.disabled,
        side: BorderSide(
          color: onPressed == null ? AppColors.border : AppColors.primary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Serving Size', style: AppTypography.sectionHeading),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people_outline, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Servings', style: AppTypography.bodyText),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildButton(
                      icon: Icons.remove,
                      tooltip: 'Decrease servings',
                      onPressed: servings > minServings
                          ? () => onChanged(servings - 1)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Semantics(
                      label: '$servings servings',
                      child: Text(
                        '$servings',
                        style: AppTypography.sectionHeading,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildButton(
                      icon: Icons.add,
                      tooltip: 'Increase servings',
                      onPressed: servings < maxServings
                          ? () => onChanged(servings + 1)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(description, style: AppTypography.supportingText),
          ],
        ),
      ),
    );
  }
}
