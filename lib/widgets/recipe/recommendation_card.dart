import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recommendation_result_model.dart';
import '../common/primary_button.dart';
import '../ingredient/ingredient_match_widget.dart';

class RecommendationCard extends StatelessWidget {
  final RecommendationResultModel result;
  final VoidCallback onViewRecipe;
  final bool isFavourite;
  final VoidCallback? onFavouritePressed;

  const RecommendationCard({
    super.key,
    required this.result,
    required this.onViewRecipe,
    this.isFavourite = false,
    this.onFavouritePressed,
  });

  Color get _matchColor {
    if (result.matchPercentage >= 80) {
      return AppColors.success;
    }

    if (result.matchPercentage >= 50) {
      return const Color(0xFF946200);
    }

    return AppColors.error;
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.secondary.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_menu,
        size: 36,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildRecipeImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 80,
        height: 80,
        child: result.recipe.imagePath.trim().isEmpty
            ? _buildPlaceholder()
            : Image.asset(
                result.recipe.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder();
                },
              ),
      ),
    );
  }

  Widget _buildRecipeMetadata({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: AppTypography.supportingText)),
      ],
    );
  }

  Widget _buildRecipeInformation() {
    final recipe = result.recipe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(recipe.name, style: AppTypography.sectionHeading),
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
        const SizedBox(height: 6),
        Text(
          recipe.isPersonal ? 'Personal Recipe' : 'Default Recipe',
          style: AppTypography.supportingText,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _buildRecipeMetadata(
              icon: Icons.schedule,
              text: '${recipe.totalTime} min',
            ),
            _buildRecipeMetadata(
              icon: Icons.restaurant_menu,
              text: recipe.difficulty,
            ),
            _buildRecipeMetadata(
              icon: Icons.people_outline,
              text: '${recipe.servings} servings',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecipeHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        if (constraints.maxWidth < 280 || textScale > 1.3) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRecipeImage(),
              const SizedBox(height: 12),
              _buildRecipeInformation(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRecipeImage(),
            const SizedBox(width: 12),
            Expanded(child: _buildRecipeInformation()),
          ],
        );
      },
    );
  }

  Widget _buildMatchLevel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _matchColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            result.isFullMatch
                ? Icons.check_circle_outline
                : Icons.analytics_outlined,
            color: _matchColor,
            size: 18,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              result.matchLevel,
              style: AppTypography.cardTitle.copyWith(color: _matchColor),
            ),
          ),
        ],
      ),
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
            _buildRecipeHeader(context),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _buildMatchLevel(),
            const SizedBox(height: 12),
            IngredientMatchWidget(
              matchedIngredients: result.matchedIngredients,
              missingIngredients: result.missingIngredients,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'View Recipe',
              icon: Icons.restaurant_menu,
              onPressed: onViewRecipe,
            ),
          ],
        ),
      ),
    );
  }
}
