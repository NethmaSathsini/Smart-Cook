import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recommendations_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/recipe/recommendation_card.dart';
import '../recipes/recipe_details_screen.dart';
import '../../controllers/favourites_controller.dart';

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  void _viewRecipe(BuildContext context, RecipeModel recipe) {
    final favouritesController = context.read<FavouritesController?>();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) {
          final screen = RecipeDetailsScreen(recipe: recipe);

          if (favouritesController == null) {
            return screen;
          }

          return ChangeNotifierProvider.value(
            value: favouritesController,
            child: screen,
          );
        },
      ),
    );
  }

  Future<void> _toggleFavourite(
    BuildContext context,
    RecipeModel recipe,
  ) async {
    final controller = context.read<FavouritesController?>();

    if (controller == null || !controller.canModify) {
      return;
    }

    final wasFavourite = controller.isRecipeFavourite(recipe);
    final success = await controller.toggleRecipeFavourite(recipe);

    if (!context.mounted) return;

    final String message;

    if (success) {
      message = wasFavourite
          ? '${recipe.name} removed from favourites.'
          : '${recipe.name} added to favourites.';
    } else {
      message = controller.operationError ?? 'Unable to update favourites.';
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildIntroduction() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What Can You Cook?', style: AppTypography.screenHeading),
        SizedBox(height: 8),
        Text(
          'Discover recipes based on the ingredients available in your kitchen.',
          style: AppTypography.bodyText,
        ),
      ],
    );
  }

  Widget _buildIngredientSummary(RecommendationsController controller) {
    final count = controller.availableIngredientCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.eco_outlined, size: 36, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count == 1
                      ? '1 Available Ingredient'
                      : '$count Available Ingredients',
                  style: AppTypography.cardTitle.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Recommendations are based on your available ingredient types.',
                  style: AppTypography.supportingText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required int count,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: AppTypography.appTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTypography.supportingText,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchSummary(RecommendationsController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        final matchingRecipes = _buildSummaryCard(
          icon: Icons.restaurant_menu,
          title: 'Matching Recipes',
          count: controller.recommendationCount,
        );

        final fullMatches = _buildSummaryCard(
          icon: Icons.check_circle_outline,
          title: 'Full Matches',
          count: controller.fullMatchCount,
        );

        if (constraints.maxWidth < 280 || textScale > 1.3) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              matchingRecipes,
              const SizedBox(height: 12),
              fullMatches,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: matchingRecipes),
            const SizedBox(width: 12),
            Expanded(child: fullMatches),
          ],
        );
      },
    );
  }

  Widget _buildFilters(RecommendationsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter by Match Level',
          style: AppTypography.sectionHeading,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: RecommendationsController.filters.map((filter) {
            final isSelected = controller.selectedFilter == filter;

            return ChoiceChip(
              label: Text(
                filter,
                style: AppTypography.supportingText.copyWith(
                  color: isSelected
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                ),
              ),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
              onSelected: (_) {
                controller.updateFilter(filter);
              },
            );
          }).toList(),
        ),
        if (controller.hasActiveFilter) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: controller.clearFilter,
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: const Text('Clear Filter'),
          ),
        ],
      ],
    );
  }

  Widget _buildResultsHeader(RecommendationsController controller) {
    final count = controller.resultCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recommended Recipes', style: AppTypography.sectionHeading),
        const SizedBox(height: 6),
        Text(
          count == 1 ? '1 result' : '$count results',
          style: AppTypography.supportingText,
        ),
        const SizedBox(height: 4),
        const Text(
          'Sorted by highest ingredient match',
          style: AppTypography.supportingText,
        ),
      ],
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    RecommendationsController controller,
  ) {
    if (!controller.hasIngredients) {
      return EmptyState(
        icon: Icons.eco_outlined,
        title: 'No Ingredients Available',
        description:
            'Add ingredients to your kitchen to discover matching recipes.',
        actionText: 'Go Back',
        onAction: () => Navigator.of(context).maybePop(),
      );
    }

    if (!controller.hasRecipes) {
      return const EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'No Recipes Available',
        description: 'Recipes must be available before recommendations can be generated.',
      );
    }

    if (!controller.hasRecommendations) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'No Matching Recipes',
        description: 'None of the available recipes match your current ingredients. Try adding more ingredients.',
        actionText: 'Go Back',
        onAction: () => Navigator.of(context).maybePop(),
      );
    }

    return EmptyState(
      icon: Icons.filter_alt_off_outlined,
      title: 'No Recipes Found',
      description: 'No recommendations match the selected filter.',
      actionText: 'Clear Filter',
      onAction: controller.clearFilter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecommendationsController>();

    final favouritesController = context.watch<FavouritesController?>();

    final results = controller.filteredRecommendations;

    if (controller.errorMessage != null || controller.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Recommendations')),
        body: SafeArea(
          child: Center(
            child: controller.errorMessage != null
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: EmptyState(
                      icon: Icons.error_outline,
                      title: 'Unable to Load Recommendations',
                      description: controller.errorMessage!,
                      actionText: 'Retry',
                      onAction: () {
                        controller.retry();
                      },
                    ),
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Recommendations')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildIntroduction(),
            const SizedBox(height: 20),
            _buildIngredientSummary(controller),
            const SizedBox(height: 16),
            _buildMatchSummary(controller),
            const SizedBox(height: 24),
            if (controller.hasRecommendations) ...[
              _buildFilters(controller),
              const SizedBox(height: 24),
              _buildResultsHeader(controller),
              const SizedBox(height: 16),
            ],
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: _buildEmptyState(context, controller),
              )
            else
              ...results.map(
                (result) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),

                  child: RecommendationCard(
                    key: ValueKey(
                      '${result.recipe.source}_${result.recipe.id}',
                    ),
                    result: result,
                    isFavourite:
                        favouritesController?.isRecipeFavourite(
                          result.recipe,
                        ) ??
                        false,
                    onFavouritePressed:
                        favouritesController == null ||
                            !favouritesController.canModify
                        ? null
                        : () => _toggleFavourite(context, result.recipe),
                    onViewRecipe: () {
                      _viewRecipe(context, result.recipe);
                    },
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
