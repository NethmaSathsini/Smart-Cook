import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recipe_form_controller.dart';
import '../../core/constants/recipe_constants.dart';
import '../../core/theme/app_typography.dart';
import '../common/custom_text_field.dart';
import 'serving_size_selector.dart';

class RecipeBasicInformationSection extends StatefulWidget {
  const RecipeBasicInformationSection({super.key});

  @override
  State<RecipeBasicInformationSection> createState() =>
      _RecipeBasicInformationSectionState();
}

class _RecipeBasicInformationSectionState
    extends State<RecipeBasicInformationSection> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _prepTimeController;
  late final TextEditingController _cookTimeController;

  @override
  void initState() {
    super.initState();

    final controller = context.read<RecipeFormController>();

    _nameController = TextEditingController(text: controller.name);

    _descriptionController = TextEditingController(
      text: controller.description,
    );

    _prepTimeController = TextEditingController(text: controller.prepTime);

    _cookTimeController = TextEditingController(text: controller.cookTime);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();

    super.dispose();
  }

  Widget _buildCategoryField(RecipeFormController controller) {
    return DropdownButtonFormField<String>(
      key: ValueKey('category_${controller.category}'),
      initialValue: RecipeConstants.categories.contains(controller.category)
          ? controller.category
          : null,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Category',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: RecipeConstants.categories.map((category) {
        return DropdownMenuItem<String>(value: category, child: Text(category));
      }).toList(),
      validator: controller.validateCategory,
      onChanged: (value) {
        if (value != null) {
          controller.updateCategory(value);
        }
      },
    );
  }

  Widget _buildDifficultyField(RecipeFormController controller) {
    return DropdownButtonFormField<String>(
      key: ValueKey('difficulty_${controller.difficulty}'),
      initialValue: RecipeConstants.difficulties.contains(controller.difficulty)
          ? controller.difficulty
          : null,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Difficulty',
        prefixIcon: Icon(Icons.speed_outlined),
      ),
      items: RecipeConstants.difficulties.map((difficulty) {
        return DropdownMenuItem<String>(
          value: difficulty,
          child: Text(difficulty),
        );
      }).toList(),
      validator: controller.validateDifficulty,
      onChanged: (value) {
        if (value != null) {
          controller.updateDifficulty(value);
        }
      },
    );
  }

  Widget _buildPrepTimeField(RecipeFormController controller) {
    return CustomTextField(
      controller: _prepTimeController,
      label: 'Prep Time (min)',
      hintText: '0',
      keyboardType: TextInputType.number,
      validator: controller.validateTime,
      onChanged: controller.updatePrepTime,
    );
  }

  Widget _buildCookTimeField(RecipeFormController controller) {
    return CustomTextField(
      controller: _cookTimeController,
      label: 'Cook Time (min)',
      hintText: '0',
      keyboardType: TextInputType.number,
      validator: controller.validateTime,
      onChanged: controller.updateCookTime,
    );
  }

  Widget _buildTimeFields(RecipeFormController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        if (constraints.maxWidth < 340 || textScale > 1.3) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPrepTimeField(controller),
              const SizedBox(height: 16),
              _buildCookTimeField(controller),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildPrepTimeField(controller)),
            const SizedBox(width: 12),
            Expanded(child: _buildCookTimeField(controller)),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecipeFormController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Basic Information', style: AppTypography.sectionHeading),
        const SizedBox(height: 8),
        const Text(
          'Enter the basic details of your recipe.',
          style: AppTypography.supportingText,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _nameController,
          label: 'Recipe Name',
          hintText: 'Enter recipe name',
          prefixIcon: Icons.restaurant_menu,
          validator: controller.validateName,
          onChanged: controller.updateName,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _descriptionController,
          label: 'Description',
          hintText: 'Describe your recipe',
          keyboardType: TextInputType.multiline,
          maxLines: 3,
          validator: controller.validateDescription,
          onChanged: controller.updateDescription,
        ),
        const SizedBox(height: 16),
        _buildCategoryField(controller),
        const SizedBox(height: 16),
        _buildDifficultyField(controller),
        const SizedBox(height: 16),
        _buildTimeFields(controller),
        const SizedBox(height: 16),
        ServingSizeSelector(
          servings: controller.servings,
          onChanged: controller.updateServings,
          description: 'Select how many people this recipe serves.',
        ),
      ],
    );
  }
}
