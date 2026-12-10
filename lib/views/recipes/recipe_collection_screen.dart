import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recipe_collection_controller.dart';
import '../../controllers/favourites_controller.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/recipe/recipe_card.dart';
import '../../widgets/recipe/recipe_filter_section.dart';
import '../../widgets/recipe/recipe_search_bar.dart';
import 'recipe_details_screen.dart';

class RecipeCollectionScreen extends StatefulWidget {
  const RecipeCollectionScreen({super.key});

  @override
  State<RecipeCollectionScreen> createState() => _RecipeCollectionScreenState();
}

class _RecipeCollectionScreenState extends State<RecipeCollectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearSearch(RecipeCollectionController controller) {
    _searchController.clear();
    controller.updateSearchQuery('');
  }

  void _clearFilters(RecipeCollectionController controller) {
    _searchController.clear();
    controller.clearFilters();
    controller.updateSearchQuery('');
  }

  Widget _buildRecipeCard(
    RecipeModel recipe,
    FavouritesController? favouritesController,
  ) {
    return RecipeCard(
      key: ValueKey('${recipe.source}_${recipe.id}'),
      name: recipe.name,
      description: recipe.description,
      totalTime: recipe.totalTime,
      difficulty: recipe.difficulty,
      servings: recipe.servings,
      imagePath: recipe.imagePath,
      isFavourite: favouritesController?.isRecipeFavourite(recipe) ?? false,
      onTap: () {
        FocusScope.of(context).unfocus();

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
      },
      onFavouritePressed: () async {
        if (favouritesController == null) {
          _showMessage('Favourite functionality will be available soon.');
          return;
        }

        final wasFavourite = favouritesController.isRecipeFavourite(recipe);

        if (!favouritesController.canModify) {
          _showMessage('Favourites are not ready. Please try again.');
          return;
        }

        final success = await favouritesController.toggleRecipeFavourite(
          recipe,
        );

        if (!mounted) return;

        if (success) {
          _showMessage(
            wasFavourite
                ? '${recipe.name} removed from favourites.'
                : '${recipe.name} added to favourites.',
          );
        } else {
          _showMessage(
            favouritesController.operationError ??
                'Unable to update favourites.',
          );
        }
      },
    );
  }

  Widget _buildRecipeList(
    List<RecipeModel> recipes,
    FavouritesController? favouritesController,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        final columnCount = constraints.maxWidth >= 1000 && textScale <= 1.3
            ? 3
            : constraints.maxWidth >= 600 && textScale <= 1.3
            ? 2
            : 1;

        const spacing = 16.0;

        final cardWidth =
            (constraints.maxWidth - (columnCount - 1) * spacing) / columnCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: recipes.map((recipe) {
            return SizedBox(
              width: cardWidth,
              child: _buildRecipeCard(recipe, favouritesController),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading recipes...', style: AppTypography.bodyText),
        ],
      ),
    );
  }

  Widget _buildErrorState(RecipeCollectionController controller) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Unable to Load Recipes',
              style: AppTypography.cardTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage ??
                  'Unable to load recipes. Please try again.',
              style: AppTypography.bodyText,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => controller.retry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionContent(
    RecipeCollectionController controller,
    FavouritesController? favouritesController,
  ) {
    final recipes = controller.filteredRecipes;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.hasError) ...[
            Text(
              controller.errorMessage!,
              style: AppTypography.bodyText,
              textAlign: TextAlign.center,
            ),
            TextButton.icon(
              onPressed: () => controller.retry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
            const SizedBox(height: 16),
          ],
          if (controller.isLoading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 16),
          ],
          const Text(
            'Discover your next delicious meal.',
            style: AppTypography.bodyText,
          ),
          const SizedBox(height: 20),
          RecipeSearchBar(
            controller: _searchController,
            onChanged: controller.updateSearchQuery,
            onClear: () => _clearSearch(controller),
          ),
          const SizedBox(height: 20),
          RecipeFilterSection(
            categories: controller.categories,
            difficulties: controller.difficulties,
            selectedCategory: controller.selectedCategory,
            selectedDifficulty: controller.selectedDifficulty,
            maximumTime: controller.maximumTime,
            hasActiveFilters: controller.hasActiveFilters,
            onCategoryChanged: controller.updateCategory,
            onDifficultyChanged: controller.updateDifficulty,
            onTimeChanged: controller.updateMaximumTime,
            onClearFilters: () => _clearFilters(controller),
          ),
          const SizedBox(height: 24),
          Text(
            '${recipes.length} '
            '${recipes.length == 1 ? 'recipe' : 'recipes'} found',
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 16),
          if (!controller.hasRecipes)
            EmptyState(
              icon: Icons.restaurant_menu,
              title: 'No Recipes Available',
              description: 'No recipes are currently available.',
              actionText: 'Refresh',
              onAction: () => controller.retry(),
            )
          else if (recipes.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: 'No Recipes Found',
              description: 'Try a different search or change your filters.',
              actionText: 'Clear filters',
              onAction: () => _clearFilters(controller),
            )
          else
            _buildRecipeList(recipes, favouritesController),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecipeCollectionController>();

    final favouritesController = context.watch<FavouritesController?>();

    Widget content;

    if (controller.isLoading && !controller.hasRecipes) {
      content = _buildLoadingState();
    } else if (controller.hasError && !controller.hasRecipes) {
      content = _buildErrorState(controller);
    } else {
      content = _buildCollectionContent(controller, favouritesController);
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Recipe Collection'),
      ),
      body: SafeArea(child: content),
    );
  }
}
