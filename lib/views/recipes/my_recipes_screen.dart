import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/favourites_controller.dart';
import '../../controllers/my_recipes_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/primary_button.dart';
import '../../widgets/recipe/personal_recipe_card.dart';
import '../../widgets/recipe/recipe_search_bar.dart';
import 'recipe_details_screen.dart';
import 'add_edit_recipe_screen.dart';

class MyRecipesScreen extends StatefulWidget {
  const MyRecipesScreen({super.key});

  @override
  State<MyRecipesScreen> createState() => _MyRecipesScreenState();
}

class _MyRecipesScreenState extends State<MyRecipesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<MyRecipesController>().searchQuery,
    );
  }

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

  void _clearSearch() {
    _searchController.clear();
    context.read<MyRecipesController>().clearSearch();
  }

  Future<void> _handleAddRecipe() async {
    FocusScope.of(context).unfocus();

    final controller = context.read<MyRecipesController>();

    if (controller.isSaving) {
      return;
    }

    final ownerId =
        controller.userId ?? (controller.isBackendEnabled ? null : 'test_user');

    if (ownerId == null || ownerId.trim().isEmpty) {
      _showMessage('Please log in again.');
      return;
    }

    final recipeId = controller.generateRecipeId();

    final recipe = await Navigator.of(context).push<RecipeModel>(
      MaterialPageRoute<RecipeModel>(
        builder: (_) =>
            AddEditRecipeScreen(recipeId: recipeId, ownerId: ownerId),
      ),
    );

    if (!mounted || recipe == null) {
      return;
    }

    final added = await controller.createRecipe(recipe);

    if (!mounted) {
      return;
    }

    if (added) {
      _clearSearch();
      _showMessage(
        controller.lastWritePending
            ? 'Change submitted. Awaiting server confirmation.'
            : 'Recipe added successfully.',
      );
    } else {
      _showMessage(controller.operationError ?? 'Unable to add the recipe.');
    }
  }

  void _handleViewRecipe(RecipeModel recipe) {
    FocusScope.of(context).unfocus();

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

  Future<void> _handleToggleFavourite(RecipeModel recipe) async {
    final controller = context.read<FavouritesController?>();

    if (controller == null) {
      _showMessage('Favourite functionality will be available soon.');
      return;
    }

    if (!controller.canModify) return;

    final wasFavourite = controller.isRecipeFavourite(recipe);
    final success = await controller.toggleRecipeFavourite(recipe);

    if (!mounted) return;

    if (success) {
      _showMessage(
        wasFavourite
            ? 'Favourite removal submitted.'
            : 'Favourite addition submitted.',
      );
    } else {
      _showMessage(controller.operationError ?? 'Unable to update favourites.');
    }
  }

  Future<void> _handleEditRecipe(RecipeModel recipe) async {
    FocusScope.of(context).unfocus();

    final controller = context.read<MyRecipesController>();

    if (controller.isSaving) {
      return;
    }

    final ownerId = recipe.ownerId;

    if (ownerId == null || ownerId.trim().isEmpty) {
      _showMessage('Unable to identify the recipe owner.');
      return;
    }

    if (controller.isBackendEnabled && ownerId != controller.userId) {
      _showMessage('You cannot edit this recipe.');
      return;
    }

    final expectedVersion = recipe.version;

    final updatedRecipe = await Navigator.of(context).push<RecipeModel>(
      MaterialPageRoute<RecipeModel>(
        builder: (_) => AddEditRecipeScreen(
          recipe: recipe,
          recipeId: recipe.id,
          ownerId: ownerId,
        ),
      ),
    );

    if (!mounted || updatedRecipe == null) {
      return;
    }

    final updated = await controller.saveUpdatedRecipe(
      updatedRecipe,
      expectedVersion: expectedVersion,
    );

    if (!mounted) {
      return;
    }

    if (updated) {
      _clearSearch();
      _showMessage(
        controller.lastWritePending
            ? 'Change submitted. Awaiting server confirmation.'
            : 'Recipe updated successfully.',
      );
    } else {
      _showMessage(controller.operationError ?? 'Unable to update the recipe.');
    }
  }

  Future<void> _handleDeleteRecipe(RecipeModel recipe) async {
    FocusScope.of(context).unfocus();

    final controller = context.read<MyRecipesController>();

    if (controller.isSaving) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Recipe'),
          content: Text(
            'Are you sure you want to delete "${recipe.name}"? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onPrimary,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    final deleted = await controller.removeRecipe(recipe.id);

    if (!mounted) {
      return;
    }

    if (deleted && !controller.hasRecipes) {
      _clearSearch();
    }

    if (deleted) {
      context.read<FavouritesController?>()?.removePersonalRecipeFavourite(
        recipe.id,
      );

      _showMessage(
        controller.lastWritePending
            ? 'Change submitted. Awaiting server confirmation.'
            : 'Recipe deleted successfully.',
      );
    } else {
      _showMessage(controller.operationError ?? 'Unable to delete the recipe.');
    }
  }

  Widget _buildRecipeCard(RecipeModel recipe) {
    return Consumer<FavouritesController?>(
      builder: (context, favouritesController, child) {
        return PersonalRecipeCard(
          key: ValueKey(recipe.id),
          recipe: recipe,
          isFavourite: favouritesController?.isRecipeFavourite(recipe) ?? false,
          onFavouritePressed:
              favouritesController == null || !favouritesController.canModify
              ? null
              : () => _handleToggleFavourite(recipe),
          onView: () => _handleViewRecipe(recipe),
          onEdit: () => _handleEditRecipe(recipe),
          onDelete: () => _handleDeleteRecipe(recipe),
        );
      },
    );
  }

  Widget _buildRecipeList(List<RecipeModel> recipes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        final columnCount = constraints.maxWidth >= 760 && textScale <= 1.3
            ? 2
            : 1;

        const spacing = 16.0;

        final cardWidth =
            (constraints.maxWidth - (columnCount - 1) * spacing) / columnCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: recipes.map((recipe) {
            return SizedBox(width: cardWidth, child: _buildRecipeCard(recipe));
          }).toList(),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading your recipes...', style: AppTypography.bodyText),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(MyRecipesController controller) {
    return EmptyState(
      icon: Icons.error_outline,
      title: 'Unable to Load Recipes',
      description:
          controller.errorMessage ??
          'Unable to load your recipes. Please try again.',
      actionText: 'Try Again',
      onAction: () => controller.retry(),
    );
  }

  Widget _buildEmptyCollection() {
    return EmptyState(
      icon: Icons.menu_book_outlined,
      title: 'No Recipes Yet',
      description:
          'Start adding your favourite homemade recipes '
          'and build your personal recipe collection.',
      actionText: 'Add Your First Recipe',
      onAction: _handleAddRecipe,
    );
  }

  Widget _buildEmptySearch() {
    return EmptyState(
      icon: Icons.search_off,
      title: 'No Recipes Found',
      description:
          'No personal recipes match your search. '
          'Try another recipe name.',
      actionText: 'Clear search',
      onAction: _clearSearch,
    );
  }

  Widget _buildContent(MyRecipesController controller) {
    if (controller.isLoading && !controller.hasRecipes) {
      return _buildLoadingState();
    }

    if (controller.hasError && !controller.hasRecipes) {
      return _buildErrorState(controller);
    }

    if (!controller.hasRecipes) {
      return _buildEmptyCollection();
    }

    final recipes = controller.filteredRecipes;

    return Column(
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
        RecipeSearchBar(
          controller: _searchController,
          onChanged: controller.updateSearchQuery,
          onClear: _clearSearch,
        ),
        const SizedBox(height: 16),
        Text(
          '${controller.resultCount} '
          '${controller.resultCount == 1 ? 'recipe' : 'recipes'} found',
          style: AppTypography.supportingText,
        ),
        const SizedBox(height: 16),
        if (recipes.isEmpty) _buildEmptySearch() else _buildRecipeList(recipes),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MyRecipesController>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Recipes'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create and manage your own recipes.',
                    style: AppTypography.bodyText,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    text: 'Add New Recipe',
                    icon: Icons.add,
                    onPressed: controller.isSaving ? null : _handleAddRecipe,
                  ),
                  if (controller.isSaving) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    const Text(
                      'Saving changes...',
                      style: AppTypography.supportingText,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 24),
                  AbsorbPointer(
                    absorbing: controller.isSaving,
                    child: _buildContent(controller),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
