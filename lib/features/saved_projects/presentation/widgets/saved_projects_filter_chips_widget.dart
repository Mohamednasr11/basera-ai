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
    return Row(
      children: [
        _buildFilterChip(0, 'الكل'),
        const SizedBox(width: 8),
        _buildFilterChip(1, 'مسودات'),
        const SizedBox(width: 8),
        _buildFilterChip(2, 'مكتملة'),
      ],
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = selectedIndex == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.darkCardBackground,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.darkCardBackground : AppColors.border,
        ),
      ),
      onSelected: (_) => onFilterChanged(index),
    );
  }
}
