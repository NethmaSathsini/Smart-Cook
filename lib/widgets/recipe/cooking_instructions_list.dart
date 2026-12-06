import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class CookingInstructionsList extends StatelessWidget {
  final List<String> instructions;

  const CookingInstructionsList({super.key, required this.instructions});

  Widget _buildInstruction(int index, String instruction) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}',
                textAlign: TextAlign.center,
                style: AppTypography.supportingText.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(instruction, style: AppTypography.bodyText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Cooking Instructions', style: AppTypography.sectionHeading),
        const SizedBox(height: 12),
        if (instructions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No cooking instructions available.',
                style: AppTypography.supportingText,
              ),
            ),
          )
        else
          for (int i = 0; i < instructions.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _buildInstruction(i, instructions[i]),
          ],
      ],
    );
  }
}
