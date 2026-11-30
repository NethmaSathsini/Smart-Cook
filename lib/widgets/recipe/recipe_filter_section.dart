import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_typography.dart';

class RecipeFilterSection extends StatelessWidget {
  final List<String> categories;
  final List<String> difficulties;
  final String selectedCategory;
  final String selectedDifficulty;
  final int? maximumTime;
  final bool hasActiveFilters;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onDifficultyChanged;
  final ValueChanged<int?> onTimeChanged;
  final VoidCallback onClearFilters;

  const RecipeFilterSection({
    super.key,
    required this.categories,
    required this.difficulties,
    required this.selectedCategory,
    required this.selectedDifficulty,
    required this.maximumTime,
    required this.hasActiveFilters,
    required this.onCategoryChanged,
    required this.onDifficultyChanged,
    required this.onTimeChanged,
    required this.onClearFilters,
  });

  Widget _buildCategoryFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = category == selectedCategory;

        return ChoiceChip(
          label: Text(category),
          selected: isSelected,
          showCheckmark: false,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          labelStyle: AppTypography.supportingText.copyWith(
            color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          onSelected: (_) => onCategoryChanged(category),
        );
      }).toList(),
    );
  }

  Widget _buildDifficultyFilter() {
    return DropdownButtonFormField<String>(
      key: ValueKey('difficulty_$selectedDifficulty'),
      initialValue: selectedDifficulty,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Difficulty'),
      items: difficulties.map((difficulty) {
        return DropdownMenuItem<String>(
          value: difficulty,
          child: Text(difficulty, style: AppTypography.bodyText),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          onDifficultyChanged(value);
        }
      },
    );
  }

  Widget _buildTimeFilter() {
    return DropdownButtonFormField<int>(
      key: ValueKey('time_$maximumTime'),
      initialValue: maximumTime ?? 0,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Total Time'),
      items: const [
        DropdownMenuItem<int>(value: 0, child: Text('All')),
        DropdownMenuItem<int>(value: 15, child: Text('15 min or less')),
        DropdownMenuItem<int>(value: 30, child: Text('30 min or less')),
        DropdownMenuItem<int>(value: 60, child: Text('60 min or less')),
      ],
      onChanged: (value) {
        if (value != null) {
          onTimeChanged(value == 0 ? null : value);
        }
      },
    );
  }

  Widget _buildDropdownFilters() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        if (constraints.maxWidth < 340 || textScale > 1.3) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDifficultyFilter(),
              const SizedBox(height: 12),
              _buildTimeFilter(),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: _buildDifficultyFilter()),
            const SizedBox(width: 12),
            Expanded(child: _buildTimeFilter()),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Categories', style: AppTypography.sectionHeading),
            TextButton(
              onPressed: hasActiveFilters ? onClearFilters : null,
              child: const Text('Clear filters'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildCategoryFilters(),
        const SizedBox(height: 16),
        _buildDropdownFilters(),
      ],
    );
  }
}
