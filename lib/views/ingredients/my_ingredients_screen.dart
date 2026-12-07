import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/ingredients_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/ingredient_form_data.dart';
import '../../models/ingredient_model.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/primary_button.dart';
import '../../widgets/ingredient/add_edit_ingredient_dialog.dart';
import '../../widgets/ingredient/ingredient_card.dart';

class MyIngredientsScreen extends StatefulWidget {
  final VoidCallback? onFindRecipes;

  const MyIngredientsScreen({super.key, this.onFindRecipes});

  @override
  State<MyIngredientsScreen> createState() => _MyIngredientsScreenState();
}

class _MyIngredientsScreenState extends State<MyIngredientsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<IngredientsController>().searchQuery,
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
    context.read<IngredientsController>().clearSearch();
  }

  Future<void> _handleAddIngredient() async {
    FocusScope.of(context).unfocus();

    final controller = context.read<IngredientsController>();

    final result = await showDialog<IngredientFormData>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditIngredientDialog(controller: controller),
    );

    if (!mounted || result == null) {
      return;
    }

    final ingredientId = 'ingredient_${DateTime.now().microsecondsSinceEpoch}';

    final added = controller.addIngredient(
      id: ingredientId,
      name: result.name,
      quantity: result.quantity,
      unit: result.unit,
    );

    if (added) {
      _clearSearch();
      _showMessage('Ingredient added successfully.');
    } else {
      _showMessage('Unable to add the ingredient.');
    }
  }

  Future<void> _handleEditIngredient(IngredientModel ingredient) async {
    FocusScope.of(context).unfocus();

    final controller = context.read<IngredientsController>();

    final result = await showDialog<IngredientFormData>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditIngredientDialog(
        controller: controller,
        ingredient: ingredient,
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    final updated = controller.updateIngredient(
      id: ingredient.id,
      name: result.name,
      quantity: result.quantity,
      unit: result.unit,
    );

    if (updated) {
      _clearSearch();
      _showMessage('Ingredient updated successfully.');
    } else {
      _showMessage('Unable to update the ingredient.');
    }
  }

  Future<void> _handleDeleteIngredient(IngredientModel ingredient) async {
    FocusScope.of(context).unfocus();

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Delete Ingredient'),
          content: Text(
            'Are you sure you want to delete '
            '"${ingredient.name}"? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    final controller = context.read<IngredientsController>();

    final deleted = controller.deleteIngredient(ingredient.id);

    if (deleted) {
      if (!controller.hasIngredients) {
        _clearSearch();
      }

      _showMessage('Ingredient deleted successfully.');
    } else {
      _showMessage('Unable to delete the ingredient.');
    }
  }

  void _handleFindRecipes() {
    FocusScope.of(context).unfocus();

    final controller = context.read<IngredientsController>();

    if (!controller.hasIngredients) {
      _showMessage('Please add at least one ingredient.');
      return;
    }

    if (widget.onFindRecipes != null) {
      widget.onFindRecipes!();
      return;
    }

    _showMessage('Recipe recommendations will be available soon.');
  }

  Widget _buildSearchField(IngredientsController controller) {
    return TextField(
      controller: _searchController,
      onChanged: controller.updateSearchQuery,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search ingredients...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: controller.searchQuery.isNotEmpty
            ? IconButton(
                onPressed: _clearSearch,
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
              )
            : null,
      ),
    );
  }

  Widget _buildIngredientCount(
    BuildContext context,
    IngredientsController controller,
  ) {
    final count = controller.ingredientCount;
    final resultCount = controller.resultCount;

    final totalLabel = count == 1
        ? '1 ingredient available'
        : '$count ingredients available';

    final resultLabel = resultCount == 1
        ? '1 ingredient found'
        : '$resultCount ingredients found';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(totalLabel, style: Theme.of(context).textTheme.titleMedium),
        if (controller.hasActiveSearch) ...[
          const SizedBox(height: 4),
          Text(resultLabel, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }

  Widget _buildIngredientList(IngredientsController controller) {
    final ingredients = controller.filteredIngredients;

    if (ingredients.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_outlined,
        title: 'No Ingredients Found',
        description: 'Try searching for another ingredient.',
        actionText: 'Clear search',
        onAction: _clearSearch,
      );
    }

    return Column(
      children: [
        for (final ingredient in ingredients)
          Padding(
            key: ValueKey(ingredient.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: IngredientCard(
              ingredient: ingredient,
              onEdit: () {
                _handleEditIngredient(ingredient);
              },
              onDelete: () {
                _handleDeleteIngredient(ingredient);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildRecommendationSection(
    BuildContext context,
    IngredientsController controller,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.restaurant_menu,
                  color: AppColors.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'What Can You Cook?',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Discover recipes using the ingredients '
              'available in your kitchen.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'Find Matching Recipes',
              icon: Icons.search,
              onPressed: controller.hasIngredients ? _handleFindRecipes : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<IngredientsController>();
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'My Ingredients',
                        style: textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.kitchen_outlined,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage the ingredients available '
                  'in your kitchen.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Add Ingredient',
                  icon: Icons.add,
                  onPressed: _handleAddIngredient,
                ),
                const SizedBox(height: 24),
                if (controller.hasIngredients) ...[
                  _buildSearchField(controller),
                  const SizedBox(height: 20),
                  _buildIngredientCount(context, controller),
                  const SizedBox(height: 16),
                  _buildIngredientList(controller),
                ] else ...[
                  EmptyState(
                    icon: Icons.kitchen_outlined,
                    title: 'No Ingredients Yet',
                    description:
                        'Add the ingredients available in '
                        'your kitchen to discover matching recipes.',
                    actionText: 'Add Your First Ingredient',
                    onAction: _handleAddIngredient,
                  ),
                ],
                const SizedBox(height: 24),
                _buildRecommendationSection(context, controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
