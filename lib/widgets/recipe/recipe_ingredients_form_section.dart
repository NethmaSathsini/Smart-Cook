import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recipe_form_controller.dart';
import '../../core/theme/app_typography.dart';
import 'ingredient_input_card.dart';

class RecipeIngredientsFormSection extends StatelessWidget {
  const RecipeIngredientsFormSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecipeFormController>();
    final ingredients = controller.ingredients;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Ingredients', style: AppTypography.sectionHeading),
        const SizedBox(height: 8),
        const Text(
          'Add the ingredients and quantities needed for your recipe.',
          style: AppTypography.supportingText,
        ),
        const SizedBox(height: 16),
        ...ingredients.asMap().entries.map((entry) {
          final index = entry.key;
          final ingredient = entry.value;

          return Padding(
            key: ValueKey(ingredient.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: IngredientInputCard(
              ingredient: ingredient,
              ingredientNumber: index + 1,
              canRemove: controller.canRemoveIngredient,
              onNameChanged: (value) {
                controller.updateIngredient(ingredient.id, name: value);
              },
              onQuantityChanged: (value) {
                controller.updateIngredient(ingredient.id, quantity: value);
              },
              onUnitChanged: (value) {
                controller.updateIngredient(ingredient.id, unit: value);
              },
              onRemove: () {
                FocusScope.of(context).unfocus();

                controller.removeIngredient(ingredient.id);
              },
              nameValidator: controller.validateIngredientName,
              quantityValidator: controller.validateIngredientQuantity,
              unitValidator: controller.validateIngredientUnit,
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: controller.addIngredient,
          icon: const Icon(Icons.add),
          label: const Text('Add Ingredient'),
        ),
      ],
    );
  }
}
