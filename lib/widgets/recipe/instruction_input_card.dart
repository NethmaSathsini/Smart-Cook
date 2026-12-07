import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/recipe_instruction_input.dart';
import '../common/custom_text_field.dart';

class InstructionInputCard extends StatefulWidget {
  final RecipeInstructionInput instruction;
  final int stepNumber;
  final bool canRemove;

  final ValueChanged<String> onInstructionChanged;
  final VoidCallback onRemove;
  final FormFieldValidator<String> instructionValidator;

  const InstructionInputCard({
    super.key,
    required this.instruction,
    required this.stepNumber,
    required this.canRemove,
    required this.onInstructionChanged,
    required this.onRemove,
    required this.instructionValidator,
  });

  @override
  State<InstructionInputCard> createState() => _InstructionInputCardState();
}

class _InstructionInputCardState extends State<InstructionInputCard> {
  late final TextEditingController _instructionController;

  @override
  void initState() {
    super.initState();

    _instructionController = TextEditingController(
      text: widget.instruction.instruction,
    );
  }

  @override
  void didUpdateWidget(covariant InstructionInputCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_instructionController.text != widget.instruction.instruction) {
      _instructionController.text = widget.instruction.instruction;
    }
  }

  @override
  void dispose() {
    _instructionController.dispose();
    super.dispose();
  }

  Widget _buildStepNumber() {
    return Container(
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        '${widget.stepNumber}',
        style: AppTypography.bodyText.copyWith(
          color: AppColors.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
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
                _buildStepNumber(),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Step ${widget.stepNumber}',
                    style: AppTypography.cardTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove step',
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
              controller: _instructionController,
              label: 'Cooking Instruction',
              hintText: 'Enter cooking instruction',
              keyboardType: TextInputType.multiline,
              maxLines: 3,
              validator: widget.instructionValidator,
              onChanged: widget.onInstructionChanged,
            ),
          ],
        ),
      ),
    );
  }
}
