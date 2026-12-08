import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class FieldItem {
  final String id;
  final String title;
  final IconData icon;

  const FieldItem({
    required this.id,
    required this.title,
    required this.icon,
  });
}

class FieldSelectionWidget extends StatelessWidget {
  final String selectedFieldId;
  final ValueChanged<String> onFieldSelected;

  static const List<FieldItem> fields = [
    FieldItem(id: 'supplements', title: 'المكملات والتغذية', icon: Icons.auto_awesome_outlined),
    FieldItem(id: 'sportswear', title: 'الملابس الرياضية', icon: Icons.work_outline_rounded),
    FieldItem(id: 'gym_equipment', title: 'معدات الجيم', icon: Icons.shield_outlined),
    FieldItem(id: 'fitness_accessories', title: 'إكسسوارات اللياقة', icon: Icons.ads_click_rounded),
    FieldItem(id: 'fitness_store', title: 'متجر لياقة بدنية', icon: Icons.storefront_outlined),
    FieldItem(id: 'new_idea', title: 'فكرة مشروع جديدة', icon: Icons.lightbulb_outline_rounded),
  ];

  const FieldSelectionWidget({
    super.key,
    required this.selectedFieldId,
    required this.onFieldSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'خلينا نعرفك أكثر',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'مشروعك في أي مجال؟',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: context.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'اختار مجال واحد أساسي. تقدر تغيره لاحقاً.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.textSecondaryColor,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.15,
          ),
          itemCount: fields.length,
          itemBuilder: (context, index) {
            final field = fields[index];
            final isSelected = field.id == selectedFieldId;
            return GestureDetector(
              onTap: () => onFieldSelected(field.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (context.isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF))
                      : context.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : context.appBorderColor,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Stack(
                  children: [
                    if (isSelected)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 12, color: Colors.white),
                        ),
                      ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (context.isDarkMode ? const Color(0xFF1D4ED8) : Colors.white)
                              : (context.isDarkMode ? const Color(0xFF334155) : AppColors.background),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          field.icon,
                          color: isSelected ? (context.isDarkMode ? Colors.white : AppColors.primary) : context.textSecondaryColor,
                          size: 24,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        field.title,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? AppColors.primary : context.textPrimaryColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
