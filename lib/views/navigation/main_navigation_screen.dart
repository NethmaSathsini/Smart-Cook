import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/sync_controller.dart';
import '../../controllers/favourites_controller.dart';
import '../../controllers/ingredients_controller.dart';
import '../../controllers/my_recipes_controller.dart';
import '../../controllers/recipe_collection_controller.dart';
import '../../controllers/recommendations_controller.dart';
import '../../services/favourite_service.dart';
import '../../services/ingredient_service.dart';
import '../../services/recipe_service.dart';
import '../favourites/favourites_screen.dart';
import '../home/home_screen.dart';
import '../ingredients/my_ingredients_screen.dart';
import '../recipes/my_recipes_screen.dart';
import '../recipes/recipe_collection_screen.dart';
import '../recommendations/recommendations_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final RecipeService? recipeService;
  final IngredientService? ingredientService;
  final FavouriteService? favouriteService;

  const MainNavigationScreen({
    super.key,
    this.recipeService,
    this.ingredientService,
    this.favouriteService,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  IngredientService? _ingredientService;
  FavouriteService? _favouriteService;

  @override
  void initState() {
    super.initState();

    _ingredientService =
        widget.ingredientService ??
        (widget.recipeService != null ? IngredientService() : null);

    _favouriteService =
        widget.favouriteService ??
        (widget.recipeService != null ? FavouriteService() : null);
  }

  void _onTabSelected(int index) {
    if (_selectedIndex == index) {
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    setState(() {
      _selectedIndex = index;
    });
  }

  void _openRecommendations(BuildContext providerContext) {
    FocusScope.of(providerContext).unfocus();

    ScaffoldMessenger.of(providerContext).hideCurrentSnackBar();

    final ingredientsController = providerContext.read<IngredientsController>();

    final recipeCollectionController = providerContext
        .read<RecipeCollectionController>();

    final myRecipesController = providerContext.read<MyRecipesController>();

    final favouritesController = providerContext.read<FavouritesController>();

    Navigator.of(providerContext).push(
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: favouritesController),
            ChangeNotifierProvider(
              create: (_) => RecommendationsController(
                ingredientsController: ingredientsController,
                recipeCollectionController: recipeCollectionController,
                myRecipesController: myRecipesController,
              ),
            ),
          ],
          child: const RecommendationsScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController?>();

    final userId = authController?.currentUser?.uid;
    final sync = context.read<SyncController?>();

    final recipeService = widget.recipeService;
    final ingredientService = _ingredientService;
    final favouriteService = _favouriteService;

    final isBackendEnabled =
        recipeService != null ||
        ingredientService != null ||
        favouriteService != null;

    if (isBackendEnabled && (userId == null || userId.trim().isEmpty)) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Your session has ended. Please log in again.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return MultiProvider(
      key: ValueKey(userId),
      providers: [
        ChangeNotifierProvider(
          create: (_) => MyRecipesController(
            recipeService: recipeService,
            userId: userId,
            syncController: sync,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => IngredientsController(
            ingredientService: ingredientService,
            userId: userId,
            syncController: sync,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              RecipeCollectionController(recipeService: recipeService),
        ),
        ChangeNotifierProvider(
          create: (_) => FavouritesController(
            favouriteService: favouriteService,
            userId: userId,
            syncController: sync,
          ),
        ),
      ],
      child: Builder(
        builder: (providerContext) {
          final screens = [
            HomeScreen(
              onBrowseRecipes: () => _onTabSelected(1),
              onIngredients: () => _onTabSelected(2),
              onFavourites: () => _onTabSelected(3),
              onMyRecipes: () => _onTabSelected(4),
              onFindRecipes: () => _openRecommendations(providerContext),
            ),
            const RecipeCollectionScreen(),
            MyIngredientsScreen(
              onFindRecipes: () => _openRecommendations(providerContext),
            ),
            FavouritesScreen(onBrowseRecipes: () => _onTabSelected(1)),
            const MyRecipesScreen(),
          ];

          return Scaffold(
            body: IndexedStack(index: _selectedIndex, children: screens),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onTabSelected,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  label: 'Recipes',
                ),
                NavigationDestination(
                  icon: Icon(Icons.kitchen_outlined),
                  selectedIcon: Icon(Icons.kitchen),
                  label: 'Ingredients',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Favourites',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'My Recipes',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
