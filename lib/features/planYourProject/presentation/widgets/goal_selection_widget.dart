import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class GoalItem {
  final String id;
  final String number;
  final String title;

  const GoalItem({
    required this.id,
    required this.number,
    required this.title,
  });
}

class GoalSelectionWidget extends StatelessWidget {
  final List<String> selectedGoalIds;
  final ValueChanged<String> onGoalToggled;

  static const List<GoalItem> goals = [
    GoalItem(id: 'new_product_evaluation', number: '01', title: 'تقييم منتج جديد'),
    GoalItem(id: 'competitor_analysis', number: '02', title: 'تحليل المنافسين'),
    GoalItem(id: 'market_opportunities', number: '03', title: 'اكتشاف فرص السوق'),
    GoalItem(id: 'product_development', number: '04', title: 'تطوير منتج حالي'),
    GoalItem(id: 'full_business_plan', number: '05', title: 'بناء خطة عمل متكاملة'),
  ];

  const GoalSelectionWidget({
    super.key,
    required this.selectedGoalIds,
    required this.onGoalToggled,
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
          'إيه اللي حابب توصله؟',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: context.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'اختار هدف أو أكثر علشان نخصص تجربتك.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.textSecondaryColor,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 24),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: goals.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final goal = goals[index];
            final isSelected = selectedGoalIds.contains(goal.id);
            return GestureDetector(
              onTap: () => onGoalToggled(goal.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (context.isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF))
                      : context.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : context.appBorderColor,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : context.cardColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : context.appBorderColor,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        goal.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? AppColors.primary : context.textPrimaryColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      goal.number,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? AppColors.primary : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'نقدر نحدث أهدافك في أي وقت من الإعدادات',
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
