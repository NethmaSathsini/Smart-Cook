import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/recipe_constants.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_ingredient_input.dart';
import '../common/custom_text_field.dart';

class IngredientInputCard extends StatefulWidget {
  final RecipeIngredientInput ingredient;
  final int ingredientNumber;
  final bool canRemove;

  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onQuantityChanged;
  final ValueChanged<String> onUnitChanged;
  final VoidCallback onRemove;

  final FormFieldValidator<String> nameValidator;
  final FormFieldValidator<String> quantityValidator;
  final FormFieldValidator<String> unitValidator;

  const IngredientInputCard({
    super.key,
    required this.ingredient,
    required this.ingredientNumber,
    required this.canRemove,
    required this.onNameChanged,
    required this.onQuantityChanged,
    required this.onUnitChanged,
    required this.onRemove,
    required this.nameValidator,
    required this.quantityValidator,
    required this.unitValidator,
  });

  @override
  State<IngredientInputCard> createState() => _IngredientInputCardState();
}

class _IngredientInputCardState extends State<IngredientInputCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.ingredient.name);

    _quantityController = TextEditingController(
      text: widget.ingredient.quantity,
    );
  }

  @override
  void didUpdateWidget(covariant IngredientInputCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_nameController.text != widget.ingredient.name) {
      _nameController.text = widget.ingredient.name;
    }

    if (_quantityController.text != widget.ingredient.quantity) {
      _quantityController.text = widget.ingredient.quantity;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();

    super.dispose();
  }

  Widget _buildQuantityField() {
    return CustomTextField(
      controller: _quantityController,
      label: 'Quantity',
      hintText: 'Enter quantity',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: widget.quantityValidator,
      onChanged: widget.onQuantityChanged,
    );
  }

  Widget _buildUnitField() {
    return DropdownButtonFormField<String>(
      key: ValueKey(
        'ingredient_${widget.ingredient.id}_${widget.ingredient.unit}',
      ),
      initialValue: RecipeConstants.units.contains(widget.ingredient.unit)
          ? widget.ingredient.unit
          : null,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Unit'),
      items: RecipeConstants.units.map((unit) {
        return DropdownMenuItem<String>(value: unit, child: Text(unit));
      }).toList(),
      validator: widget.unitValidator,
      onChanged: (value) {
        if (value != null) {
          widget.onUnitChanged(value);
        }
      },
    );
  }

  Widget _buildQuantityAndUnitFields() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        final useVerticalLayout = constraints.maxWidth < 320 || textScale > 1.3;

        if (useVerticalLayout) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildQuantityField(),
              const SizedBox(height: 12),
              _buildUnitField(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildQuantityField()),
            const SizedBox(width: 12),
            Expanded(child: _buildUnitField()),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ingredient ${widget.ingredientNumber}',
                    style: AppTypography.cardTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ingredient',
                  onPressed: widget.canRemove ? widget.onRemove : null,
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.error,
                    disabledForegroundColor: AppColors.disabled,
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _nameController,
              label: 'Ingredient Name',
              hintText: 'Enter ingredient name',
              validator: widget.nameValidator,
              onChanged: widget.onNameChanged,
            ),
            const SizedBox(height: 12),
            _buildQuantityAndUnitFields(),
          ],
        ),
      ),
    );
  }
}
