import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class RecipeCard extends StatelessWidget {
  final String name;
  final String description;
  final String? imagePath;
  final int totalTime;
  final String difficulty;
  final int servings;
  final bool isFavourite;
  final VoidCallback? onTap;
  final VoidCallback? onFavouritePressed;

  const RecipeCard({
    super.key,
    required this.name,
    required this.description,
    this.imagePath,
    required this.totalTime,
    required this.difficulty,
    required this.servings,
    this.isFavourite = false,
    this.onTap,
    this.onFavouritePressed,
  });

  Widget _buildPlaceholder() {
    return const ColoredBox(
      color: AppColors.divider,
      child: Center(
        child: Icon(Icons.restaurant_menu, size: 56, color: AppColors.primary),
      ),
    );
  }

  Widget _buildImage() {
    final path = imagePath;

    return SizedBox(
      height: 160,
      width: double.infinity,
      child: path == null || path.trim().isEmpty
          ? _buildPlaceholder()
          : Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder();
              },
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

  Color _getDifficultyColor() {
    switch (difficulty.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildImage(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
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
                            isFavourite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isFavourite
                                ? AppColors.favourite
                                : AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: AppTypography.supportingText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _buildDetail(
                        Icons.access_time,
                        '$totalTime min',
                        AppColors.textSecondary,
                      ),
                      _buildDetail(
                        Icons.restaurant_menu,
                        difficulty,
                        _getDifficultyColor(),
                      ),
                      _buildDetail(
                        Icons.people_outline,
                        '$servings servings',
                        AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
