import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recipe_details_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../../widgets/recipe/serving_size_selector.dart';
import '../../widgets/recipe/recipe_ingredients_list.dart';
import '../../widgets/recipe/cooking_instructions_list.dart';
import '../../controllers/favourites_controller.dart';

class RecipeDetailsScreen extends StatelessWidget {
  final RecipeModel recipe;

  const RecipeDetailsScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecipeDetailsController(recipe: recipe),
      child: const _RecipeDetailsView(),
    );
  }
}

class _RecipeDetailsView extends StatelessWidget {
  const _RecipeDetailsView();

  Future<void> _toggleFavourite(
    BuildContext context,
    RecipeModel recipe,
    FavouritesController? favouritesController,
  ) async {
    String message;

    if (favouritesController == null) {
      message = 'Favourite functionality will be available soon.';
    } else {
      final wasFavourite = favouritesController.isRecipeFavourite(recipe);

      if (!favouritesController.canModify) return;

      final success = await favouritesController.toggleRecipeFavourite(recipe);

      if (!context.mounted) return;

      if (success) {
        message = wasFavourite
            ? '${recipe.name} removed from favourites.'
            : '${recipe.name} added to favourites.';
      } else {
        message =
            favouritesController.operationError ??
            'Unable to update favourites.';
      }
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.divider,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_menu,
        size: 72,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildRecipeImage(RecipeModel recipe) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: recipe.imagePath.trim().isEmpty
            ? _buildImagePlaceholder()
            : Image.asset(
                recipe.imagePath,
                fit: BoxFit.cover,
                semanticLabel: recipe.name,
                errorBuilder: (context, error, stackTrace) {
                  return _buildImagePlaceholder();
                },
              ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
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

  Widget _buildLabel({required String text, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTypography.supportingText.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildRecipeInformation(RecipeModel recipe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(recipe.name, style: AppTypography.screenHeading),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildLabel(text: recipe.category, color: AppColors.primary),
            _buildLabel(
              text: recipe.difficulty,
              color: _getDifficultyColor(recipe.difficulty),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(recipe.description, style: AppTypography.bodyText),
      ],
    );
  }

  Widget _buildTimeItem({
    required IconData icon,
    required String label,
    required int minutes,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          '$minutes min',
          textAlign: TextAlign.center,
          style: AppTypography.cardTitle,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.supportingText,
        ),
      ],
    );
  }

  Widget _buildTimeInformation(RecipeModel recipe) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

            final items = [
              _buildTimeItem(
                icon: Icons.timer_outlined,
                label: 'Prep Time',
                minutes: recipe.prepTime,
              ),
              _buildTimeItem(
                icon: Icons.soup_kitchen_outlined,
                label: 'Cook Time',
                minutes: recipe.cookTime,
              ),
              _buildTimeItem(
                icon: Icons.access_time,
                label: 'Total Time',
                minutes: recipe.totalTime,
              ),
            ];

            if (constraints.maxWidth < 240 || textScale > 1.3) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                    ],
                    items[i],
                  ],
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final item in items) Expanded(child: item)],
            );
          },
        ),
      ),
    );
  }

  Widget _buildServingSection(RecipeDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServingSizeSelector(
          servings: controller.currentServings,
          onChanged: controller.updateServings,
        ),
        if (controller.isServingSizeChanged) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: controller.resetServings,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset serving size'),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecipeDetailsController>();
    final recipe = controller.recipe;

    final favouritesController = context.watch<FavouritesController?>();

    final isFavourite =
        favouritesController?.isRecipeFavourite(recipe) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        actions: [
          IconButton(
            onPressed: favouritesController?.canModify == false
                ? null
                : () => _toggleFavourite(context, recipe, favouritesController),
            tooltip: isFavourite
                ? 'Remove from favourites'
                : 'Add to favourites',
            icon: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              color: isFavourite ? AppColors.favourite : AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildRecipeImage(recipe),
                  const SizedBox(height: 20),
                  _buildRecipeInformation(recipe),
                  const SizedBox(height: 20),
                  _buildTimeInformation(recipe),
                  const SizedBox(height: 24),
                  _buildServingSection(controller),
                  const SizedBox(height: 24),
                  RecipeIngredientsList(
                    ingredients: controller.adjustedIngredients,
                  ),
                  const SizedBox(height: 24),
                  CookingInstructionsList(instructions: recipe.instructions),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
