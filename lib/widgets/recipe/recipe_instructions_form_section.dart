import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/recipe_form_controller.dart';
import '../../core/theme/app_typography.dart';
import 'instruction_input_card.dart';

class RecipeInstructionsFormSection extends StatelessWidget {
  const RecipeInstructionsFormSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecipeFormController>();
    final instructions = controller.instructions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Cooking Instructions', style: AppTypography.sectionHeading),
        const SizedBox(height: 8),
        const Text(
          'Add the cooking instructions in the correct order.',
          style: AppTypography.supportingText,
        ),
        const SizedBox(height: 16),
        ...instructions.asMap().entries.map((entry) {
          final index = entry.key;
          final instruction = entry.value;

          return Padding(
            key: ValueKey(instruction.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: InstructionInputCard(
              instruction: instruction,
              stepNumber: index + 1,
              canRemove: controller.canRemoveInstruction,
              onInstructionChanged: (value) {
                controller.updateInstruction(instruction.id, value);
              },
              onRemove: () {
                FocusScope.of(context).unfocus();

                controller.removeInstruction(instruction.id);
              },
              instructionValidator: controller.validateInstruction,
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: controller.addInstruction,
          icon: const Icon(Icons.add),
          label: const Text('Add Step'),
        ),
      ],
    );
  }
}
