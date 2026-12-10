import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class KitchenSummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final int? count;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onTap;

  const KitchenSummaryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.count,
    this.isLoading = false,
    this.hasError = false,
  });

  String get countLabel => hasError
      ? '—'
      : isLoading
      ? '…'
      : count?.toString() ?? ' ';

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: AppColors.primary),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(countLabel, style: AppTypography.screenHeading),
              const SizedBox(height: 4),
              Text(title, style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              Text(description, style: AppTypography.supportingText),
            ],
          ),
        ),
      ),
    );
  }
}
