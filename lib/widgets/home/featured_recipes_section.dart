import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../recipe/recipe_card.dart';

class FeaturedRecipesSection extends StatelessWidget {
  final List<RecipeModel> recipes;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Set<String> favouriteKeys;
  final VoidCallback onViewAll;
  final ValueChanged<RecipeModel> onRecipeTap;
  final ValueChanged<RecipeModel> onFavouritePressed;

  const FeaturedRecipesSection({
    super.key,
    required this.recipes,
    required this.onViewAll,
    required this.onRecipeTap,
    required this.onFavouritePressed,
    this.favouriteKeys = const {},
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Featured Recipes',
                style: AppTypography.sectionHeading,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: Text(
                'View All',
                style: AppTypography.bodyText.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (errorMessage != null)
          Column(
            children: [
              Text(errorMessage!, textAlign: TextAlign.center),
              if (onRetry != null)
                TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          )
        else if (isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (recipes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No featured recipes available.',
              style: AppTypography.supportingText,
              textAlign: TextAlign.center,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth < 280
                  ? constraints.maxWidth
                  : 280.0;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int index = 0; index < recipes.length; index++) ...[
                      if (index > 0) const SizedBox(width: 12),
                      SizedBox(
                        width: cardWidth,
                        child: RecipeCard(
                          name: recipes[index].name,
                          description: recipes[index].description,
                          totalTime: recipes[index].totalTime,
                          difficulty: recipes[index].difficulty,
                          servings: recipes[index].servings,
                          imagePath: recipes[index].imagePath,
                          isFavourite: favouriteKeys.contains(
                            '${recipes[index].source}_${recipes[index].id}',
                          ),
                          onTap: () => onRecipeTap(recipes[index]),
                          onFavouritePressed: () =>
                              onFavouritePressed(recipes[index]),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
