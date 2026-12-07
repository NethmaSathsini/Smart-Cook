import 'package:flutter/material.dart';

import '../../controllers/ingredients_controller.dart';
import '../../core/constants/recipe_constants.dart';
import '../../models/ingredient_form_data.dart';
import '../../models/ingredient_model.dart';
import '../common/custom_text_field.dart';
import '../common/primary_button.dart';

class AddEditIngredientDialog extends StatefulWidget {
  final IngredientsController controller;
  final IngredientModel? ingredient;

  const AddEditIngredientDialog({
    super.key,
    required this.controller,
    this.ingredient,
  });

  @override
  State<AddEditIngredientDialog> createState() =>
      _AddEditIngredientDialogState();
}

class _AddEditIngredientDialogState extends State<AddEditIngredientDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;

  late String _selectedUnit;

  bool _showValidationErrors = false;

  bool get _isEditMode => widget.ingredient != null;

  @override
  void initState() {
    super.initState();

    final ingredient = widget.ingredient;

    _nameController = TextEditingController(text: ingredient?.name ?? '');

    _quantityController = TextEditingController(
      text: ingredient?.quantity.toString() ?? '',
    );

    _selectedUnit = ingredient?.unit ?? 'g';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();

    super.dispose();
  }

  void _handleSave() {
    FocusScope.of(context).unfocus();

    setState(() {
      _showValidationErrors = true;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final quantity = double.tryParse(_quantityController.text.trim());

    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return;
    }

    final formData = IngredientFormData(
      name: _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' '),
      quantity: quantity,
      unit: _selectedUnit,
    );

    Navigator.of(context).pop(formData);
  }

  void _handleCancel() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(_isEditMode ? 'Edit Ingredient' : 'Add Ingredient'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          autovalidateMode: _showValidationErrors
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditMode
                    ? 'Update your available ingredient details.'
                    : 'Add an ingredient available in your kitchen.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _nameController,
                label: 'Ingredient Name',
                hintText: 'e.g. Carrot',
                prefixIcon: Icons.eco_outlined,
                validator: (value) {
                  return widget.controller.validateName(
                    value,
                    excludeId: widget.ingredient?.id,
                  );
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _quantityController,
                label: 'Quantity',
                hintText: 'e.g. 200',
                prefixIcon: Icons.numbers_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: widget.controller.validateQuantity,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedUnit,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Unit',
                  prefixIcon: Icon(Icons.straighten_outlined),
                ),
                items: RecipeConstants.units.map((unit) {
                  return DropdownMenuItem<String>(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _selectedUnit = value;
                  });
                },
                validator: widget.controller.validateUnit,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: _isEditMode ? 'Update Ingredient' : 'Add Ingredient',
                onPressed: _handleSave,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _handleCancel,
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
