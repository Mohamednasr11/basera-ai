import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SavedProjectsFilterChipsWidget extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onFilterChanged;

  const SavedProjectsFilterChipsWidget({
    super.key,
    required this.selectedIndex,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFilterChip(context, 0, 'الكل'),
        _buildFilterChip(context, 1, 'مسودات'),
        _buildFilterChip(context, 2, 'مكتملة'),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, int index, String label) {
    final isSelected = selectedIndex == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : context.textPrimaryColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: context.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : context.appBorderColor,
        ),
      ),
      onSelected: (_) => onFilterChanged(index),
    );
  }
}
