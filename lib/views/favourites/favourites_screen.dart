import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/favourites_controller.dart';
import '../../controllers/my_recipes_controller.dart';
import '../../controllers/recipe_collection_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/recipe/recipe_card.dart';
import '../recipes/recipe_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  final VoidCallback? onBrowseRecipes;

  const FavouritesScreen({super.key, this.onBrowseRecipes});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<FavouritesController>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch(FavouritesController controller) {
    _searchController.clear();
    controller.clearSearch();
  }

  void _removeFavourite(FavouritesController controller, RecipeModel recipe) {
    final removed = controller.removeFavourite(
      recipeId: recipe.id,
      recipeSource: recipe.source,
    );

    if (removed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${recipe.name} removed from favourites.')),
        );
    }
  }

  void _openRecipe(RecipeModel recipe, FavouritesController controller) {
    FocusScope.of(context).unfocus();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: RecipeDetailsScreen(recipe: recipe),
        ),
      ),
    );
  }

  Widget _buildSearchField(FavouritesController controller) {
    return TextField(
      controller: _searchController,
      onChanged: controller.updateSearchQuery,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search favourites...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                onPressed: () => _clearSearch(controller),
                icon: const Icon(Icons.clear),
                tooltip: 'Clear search',
              )
            : null,
      ),
    );
  }

  Widget _buildRecipeCard(RecipeModel recipe, FavouritesController controller) {
    return RecipeCard(
      key: ValueKey('${recipe.source}_${recipe.id}'),
      name: recipe.name,
      description: recipe.description,
      imagePath: recipe.imagePath,
      totalTime: recipe.totalTime,
      difficulty: recipe.difficulty,
      servings: recipe.servings,
      isFavourite: true,
      onTap: () => _openRecipe(recipe, controller),
      onFavouritePressed: () => _removeFavourite(controller, recipe),
    );
  }

  Widget _buildRecipeList(
    List<RecipeModel> recipes,
    FavouritesController controller,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        final int columns;

        if (textScale > 1.3) {
          columns = 1;
        } else if (constraints.maxWidth >= 1000) {
          columns = 3;
        } else if (constraints.maxWidth >= 600) {
          columns = 2;
        } else {
          columns = 1;
        }

        const spacing = 16.0;

        final cardWidth =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final recipe in recipes)
              SizedBox(
                width: cardWidth,
                child: _buildRecipeCard(recipe, controller),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FavouritesController>();

    final collectionController = context.watch<RecipeCollectionController>();

    final myRecipesController = context.watch<MyRecipesController>();

    final favouriteRecipes = controller.getFavouriteRecipes(
      defaultRecipes: collectionController.recipes,
      personalRecipes: myRecipesController.recipes,
    );

    final filteredRecipes = controller.getFilteredFavouriteRecipes(
      defaultRecipes: collectionController.recipes,
      personalRecipes: myRecipesController.recipes,
    );

    final count = filteredRecipes.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Your Favourite Recipes',
                    style: AppTypography.screenHeading,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All your favourite meals in one place.',
                    style: AppTypography.bodyText.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (favouriteRecipes.isEmpty)
                    EmptyState(
                      icon: Icons.favorite_border,
                      title: 'No Favourites Yet',
                      description:
                          'Save your favourite recipes by '
                          'tapping the heart icon.',
                      actionText: widget.onBrowseRecipes == null
                          ? null
                          : 'Browse Recipes',
                      onAction: widget.onBrowseRecipes,
                    )
                  else ...[
                    _buildSearchField(controller),
                    const SizedBox(height: 16),
                    Text(
                      count == 1
                          ? '1 favourite recipe'
                          : '$count favourite recipes',
                      style: AppTypography.supportingText,
                    ),
                    const SizedBox(height: 16),
                    if (filteredRecipes.isEmpty)
                      EmptyState(
                        icon: Icons.search_off,
                        title: 'No Recipes Found',
                        description:
                            'Try searching with a different '
                            'recipe name.',
                        actionText: 'Clear Search',
                        onAction: () => _clearSearch(controller),
                      )
                    else
                      _buildRecipeList(filteredRecipes, controller),
                  ],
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
