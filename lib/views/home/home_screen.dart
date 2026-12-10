import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/sync_controller.dart';

import '../../core/constants/app_branding.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/data/sample_recipes.dart';

import '../../controllers/favourites_controller.dart';
import '../../controllers/ingredients_controller.dart';
import '../../controllers/my_recipes_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/recipe_collection_controller.dart';

import '../../widgets/home/welcome_section.dart';
import '../../widgets/home/recommendation_banner.dart';
import '../../widgets/home/kitchen_summary_card.dart';
import '../../widgets/home/featured_recipes_section.dart';
import '../../widgets/home/account_menu.dart';

import '../recipes/recipe_details_screen.dart';
import '../auth/login_screen.dart';
import '../auth/auth_gate.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onBrowseRecipes;
  final VoidCallback? onIngredients;
  final VoidCallback? onFavourites;
  final VoidCallback? onMyRecipes;
  final VoidCallback? onFindRecipes;

  const HomeScreen({
    super.key,
    this.onBrowseRecipes,
    this.onIngredients,
    this.onFavourites,
    this.onMyRecipes,
    this.onFindRecipes,
  });

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleLogout(BuildContext context) async {
    final authController = context.read<AuthController?>();

    final recipeService = context
        .read<RecipeCollectionController?>()
        ?.recipeService;

    if (authController == null) {
      _showMessage(context, 'Logout functionality will be available soon.');
      return;
    }

    if (authController.isLoading) {
      return;
    }

    if (context.read<SyncController?>()?.hasPendingWrites == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Wait for pending changes to synchronize before logging out.',
          ),
        ),
      );
      return;
    }
    final success = await authController.logout();

    if (!context.mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).clearSnackBars();
      if (context.findAncestorWidgetOfExactType<AuthGate>() != null) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => LoginScreen(recipeService: recipeService),
        ),
        (route) => false,
      );
    } else {
      _showMessage(
        context,
        authController.errorMessage ?? 'Unable to log out. Please try again.',
      );
    }
  }

  double _measureTextHeight(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );

    painter.layout(maxWidth: maxWidth);

    final height = painter.height;

    painter.dispose();

    return height;
  }

  Widget _buildKitchenSummary(BuildContext context) {
    final favouritesController = context.watch<FavouritesController?>();

    final ingredientsController = context.watch<IngredientsController?>();

    final myRecipesController = context.watch<MyRecipesController?>();

    final cards = [
      KitchenSummaryCard(
        icon: Icons.kitchen_outlined,
        title: 'Ingredients',
        description: 'Available ingredients',
        count: ingredientsController?.ingredientCount ?? 0,
        isLoading: ingredientsController?.isLoading ?? false,
        hasError: ingredientsController?.hasError ?? false,
        onTap:
            onIngredients ??
            () =>
                _showMessage(context, 'My Ingredients will be available soon.'),
      ),
      KitchenSummaryCard(
        icon: Icons.menu_book_outlined,
        title: 'My Recipes',
        description: 'Personal recipes',
        count: myRecipesController?.recipeCount ?? 0,
        isLoading: myRecipesController?.isLoading ?? false,
        hasError: myRecipesController?.hasError ?? false,
        onTap:
            onMyRecipes ??
            () => _showMessage(context, 'My Recipes will be available soon.'),
      ),
      KitchenSummaryCard(
        icon: Icons.favorite_border,
        title: 'Favourites',
        description: 'Saved recipes',
        count: favouritesController?.favouriteCount ?? 0,
        isLoading: favouritesController?.isLoading ?? false,
        hasError: favouritesController?.hasError ?? false,
        onTap:
            onFavourites ??
            () => _showMessage(context, 'Favourites will be available soon.'),
      ),
      KitchenSummaryCard(
        icon: Icons.restaurant_menu,
        title: 'Browse Recipes',
        description: 'Discover new dishes',
        onTap:
            onBrowseRecipes ??
            () => _showMessage(
              context,
              'Recipe Collection will be available soon.',
            ),
      ),
    ];

    final hasError =
        (ingredientsController?.hasError ?? false) ||
        (myRecipesController?.hasError ?? false) ||
        (favouritesController?.hasError ?? false);
    final isLoading =
        (ingredientsController?.isLoading ?? false) ||
        (myRecipesController?.isLoading ?? false) ||
        (favouritesController?.isLoading ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLoading) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          const Text('Loading your kitchen...'),
          const SizedBox(height: 12),
        ],
        if (hasError) ...[
          const Text('Unable to load some kitchen data.'),
          TextButton(
            onPressed: () async {
              await Future.wait<void>([
                if (ingredientsController?.hasError ?? false)
                  ingredientsController!.retry(),
                if (myRecipesController?.hasError ?? false)
                  myRecipesController!.retry(),
                if (favouritesController?.hasError ?? false)
                  favouritesController!.retry(),
              ]);
            },
            child: const Text('Retry'),
          ),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

            final columnCount = constraints.maxWidth >= 760 && textScale <= 1.2
                ? 4
                : constraints.maxWidth >= 300 && textScale <= 1.3
                ? 2
                : 1;

            if (columnCount == 1) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    cards[i],
                  ],
                ],
              );
            }

            final cardWidth =
                (constraints.maxWidth - (columnCount - 1) * 12) / columnCount;

            final contentWidth = cardWidth - 32;

            double cardHeight = 0;

            for (final card in cards) {
              final countHeight = _measureTextHeight(
                context,
                card.countLabel,
                AppTypography.screenHeading,
                contentWidth,
              );

              final titleHeight = _measureTextHeight(
                context,
                card.title,
                AppTypography.cardTitle,
                contentWidth,
              );

              final descriptionHeight = _measureTextHeight(
                context,
                card.description,
                AppTypography.supportingText,
                contentWidth,
              );

              final requiredHeight =
                  32 +
                  44 +
                  12 +
                  countHeight +
                  4 +
                  titleHeight +
                  4 +
                  descriptionHeight;

              if (requiredHeight > cardHeight) {
                cardHeight = requiredHeight;
              }
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: cardHeight.ceilToDouble() + 8,
              ),
              itemBuilder: (context, index) => cards[index],
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final favouritesController = context.watch<FavouritesController?>();

    final authController = context.watch<AuthController?>();

    final recipeCollectionController = context
        .watch<RecipeCollectionController?>();

    final featuredRecipes = recipeCollectionController == null
        ? SampleRecipes.featuredRecipes
        : recipeCollectionController.recipes.take(2).toList();

    final profileName = authController?.currentProfile?.fullName.trim();

    final displayName = authController?.currentUser?.displayName?.trim();

    final userName = profileName != null && profileName.isNotEmpty
        ? profileName
        : displayName != null && displayName.isNotEmpty
        ? displayName
        : 'Chef';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          AccountMenu(onLogout: () => _handleLogout(context)),
          const SizedBox(width: 8),
        ],
        title: Row(
          children: [
            Image.asset(
              AppBranding.logoPath,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              semanticLabel: 'Smart Cook logo',
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Text(
                AppBranding.appName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WelcomeSection(userName: userName),

              const SizedBox(height: 24),

              RecommendationBanner(
                onPressed:
                    onFindRecipes ??
                    () => _showMessage(
                      context,
                      'Recipe recommendations will be available soon.',
                    ),
              ),

              const SizedBox(height: 24),

              const Text('Your Kitchen', style: AppTypography.sectionHeading),

              const SizedBox(height: 16),

              _buildKitchenSummary(context),

              const SizedBox(height: 24),

              FeaturedRecipesSection(
                recipes: featuredRecipes,
                isLoading: recipeCollectionController?.isLoading ?? false,
                errorMessage: recipeCollectionController?.errorMessage,
                onRetry: recipeCollectionController == null
                    ? null
                    : () async {
                        await recipeCollectionController.retry();
                      },
                favouriteKeys:
                    favouritesController?.favourites
                        .map((favourite) => favourite.id)
                        .toSet() ??
                    <String>{},
                onViewAll:
                    onBrowseRecipes ??
                    () => _showMessage(
                      context,
                      'Recipe Collection will be available soon.',
                    ),
                onRecipeTap: (recipe) {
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
                onFavouritePressed: (recipe) async {
                  if (favouritesController == null) {
                    _showMessage(
                      context,
                      'Favourite functionality will be available soon.',
                    );
                    return;
                  }

                  if (!favouritesController.canModify) {
                    _showMessage(
                      context,
                      favouritesController.errorMessage ??
                          'Please wait until favourites are ready.',
                    );
                    return;
                  }

                  final wasFavourite = favouritesController.isRecipeFavourite(
                    recipe,
                  );

                  final success = await favouritesController
                      .toggleRecipeFavourite(recipe);

                  if (!context.mounted) return;

                  if (success) {
                    _showMessage(
                      context,
                      wasFavourite
                          ? 'Favourite removal submitted.'
                          : 'Favourite addition submitted.',
                    );
                  } else {
                    _showMessage(
                      context,
                      favouritesController.operationError ??
                          'Unable to update favourites.',
                    );
                  }
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
