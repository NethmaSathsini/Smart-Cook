import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recipe_form_controller.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_model.dart';
import '../../widgets/common/primary_button.dart';
import '../../widgets/recipe/recipe_basic_information_section.dart';
import '../../widgets/recipe/recipe_ingredients_form_section.dart';
import '../../widgets/recipe/recipe_instructions_form_section.dart';

class AddEditRecipeScreen extends StatelessWidget {
  final RecipeModel? recipe;
  final String recipeId;
  final String ownerId;

  const AddEditRecipeScreen({
    super.key,
    this.recipe,
    required this.recipeId,
    required this.ownerId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecipeFormController(recipe: recipe),
      child: _AddEditRecipeView(recipeId: recipeId, ownerId: ownerId),
    );
  }
}

class _AddEditRecipeView extends StatefulWidget {
  final String recipeId;
  final String ownerId;

  const _AddEditRecipeView({required this.recipeId, required this.ownerId});

  @override
  State<_AddEditRecipeView> createState() => _AddEditRecipeViewState();
}

class _AddEditRecipeViewState extends State<_AddEditRecipeView> {
  final _formKey = GlobalKey<FormState>();

  bool _allowPop = false;
  bool _isDiscardDialogOpen = false;
  bool _showValidationErrors = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _closeScreen([RecipeModel? recipe]) {
    if (!mounted || _allowPop) {
      return;
    }

    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(recipe);
      }
    });
  }

  Future<void> _handleCancel() async {
    if (_allowPop || _isDiscardDialogOpen) {
      return;
    }

    FocusScope.of(context).unfocus();

    final controller = context.read<RecipeFormController>();

    if (!controller.hasUnsavedChanges) {
      _closeScreen();
      return;
    }

    _isDiscardDialogOpen = true;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard Changes?'),
          content: const Text(
            'You have unsaved changes. '
            'Are you sure you want to leave without saving?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    _isDiscardDialogOpen = false;

    if (!mounted || confirmed != true) {
      return;
    }

    _closeScreen();
  }

  void _handleSave() {
    if (_allowPop) {
      return;
    }

    FocusScope.of(context).unfocus();

    final controller = context.read<RecipeFormController>();

    setState(() {
      _showValidationErrors = true;
    });

    final fieldsValid = _formKey.currentState?.validate() ?? false;

    if (!fieldsValid || !controller.isFormValid) {
      _showMessage('Please complete all required fields correctly.');
      return;
    }

    final recipe = controller.buildRecipe(
      recipeId: widget.recipeId,
      ownerId: widget.ownerId,
    );

    if (recipe == null) {
      _showMessage('Unable to prepare the recipe. Please try again.');
      return;
    }

    _closeScreen(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecipeFormController>();
    final isEditMode = controller.isEditMode;

    return PopScope<RecipeModel>(
      canPop: _allowPop || !controller.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleCancel();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditMode ? 'Edit Recipe' : 'Add Recipe'),
          leading: IconButton(
            tooltip: 'Go back',
            onPressed: _handleCancel,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _showValidationErrors
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isEditMode
                            ? 'Update your homemade recipe.'
                            : 'Create your own homemade recipe.',
                        style: AppTypography.bodyText,
                      ),
                      const SizedBox(height: 24),
                      const RecipeBasicInformationSection(),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 24),
                      const RecipeIngredientsFormSection(),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 24),
                      const RecipeInstructionsFormSection(),
                      const SizedBox(height: 32),
                      PrimaryButton(
                        text: isEditMode ? 'Update Recipe' : 'Save Recipe',
                        icon: Icons.save_outlined,
                        onPressed: _handleSave,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _handleCancel,
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
