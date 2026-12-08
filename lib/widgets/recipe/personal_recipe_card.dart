import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';

class PersonalRecipeCard extends StatelessWidget {
  final RecipeModel recipe;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isFavourite;
  final VoidCallback? onFavouritePressed;

  const PersonalRecipeCard({
    super.key,
    required this.recipe,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
    this.isFavourite = false,
    this.onFavouritePressed,
  });

  Color _getDifficultyColor() {
    switch (recipe.difficulty.toLowerCase()) {
      case 'easy':
        return AppColors.success;
      case 'medium':
        return const Color(0xFF946200);
      case 'hard':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _buildPlaceholder() {
    return const ColoredBox(
      color: AppColors.divider,
      child: Center(
        child: Icon(Icons.restaurant_menu, size: 36, color: AppColors.primary),
      ),
    );
  }

  Widget _buildImage({required bool compact}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: compact ? 80 : double.infinity,
        height: compact ? 80 : 140,
        child: recipe.imagePath.trim().isEmpty
            ? _buildPlaceholder()
            : Image.asset(
                recipe.imagePath,
                fit: BoxFit.cover,
                semanticLabel: recipe.name,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder();
                },
              ),
      ),
    );
  }

  Widget _buildDetail(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: AppTypography.supportingText.copyWith(color: color),
            softWrap: true,
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                recipe.name,
                style: AppTypography.cardTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onFavouritePressed != null)
              IconButton(
                onPressed: onFavouritePressed,
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                icon: Icon(
                  isFavourite ? Icons.favorite : Icons.favorite_border,
                  color: isFavourite
                      ? AppColors.favourite
                      : AppColors.textSecondary,
                ),
              ),
          ],
        ),

        const SizedBox(height: 8),
        Text(
          recipe.description,
          style: AppTypography.supportingText,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _buildDetail(
              Icons.access_time,
              '${recipe.totalTime} min',
              AppColors.textSecondary,
            ),
            _buildDetail(
              Icons.restaurant_menu,
              recipe.difficulty,
              _getDifficultyColor(),
            ),
            _buildDetail(
              Icons.people_outline,
              '${recipe.servings} servings',
              AppColors.textSecondary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }

  Widget _buildActions() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      runSpacing: 4,
      children: [
        _buildActionButton(
          label: 'View',
          icon: Icons.visibility_outlined,
          color: AppColors.primary,
          onPressed: onView,
        ),
        _buildActionButton(
          label: 'Edit',
          icon: Icons.edit_outlined,
          color: AppColors.primary,
          onPressed: onEdit,
        ),
        _buildActionButton(
          label: 'Delete',
          icon: Icons.delete_outline,
          color: AppColors.error,
          onPressed: onDelete,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale =
                    MediaQuery.textScalerOf(context).scale(14) / 14;

                final useHorizontalLayout =
                    constraints.maxWidth >= 260 && textScale <= 1.3;

                if (useHorizontalLayout) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImage(compact: true),
                      const SizedBox(width: 12),
                      Expanded(child: _buildRecipeInformation()),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImage(compact: false),
                    const SizedBox(height: 12),
                    _buildRecipeInformation(),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 4),
            _buildActions(),
          ],
        ),
      ),
    );
  }
}
