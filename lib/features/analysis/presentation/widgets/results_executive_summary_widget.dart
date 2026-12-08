import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ResultsExecutiveSummaryWidget extends StatelessWidget {
  const ResultsExecutiveSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الملخص التنفيذي', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('فرصة واضحة في سوق نشط', style: AppTextStyles.heading2.copyWith(fontSize: 20, fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
          const SizedBox(height: 10),
          Text(
            'يستهدف مشروعك شريحة السوق المحددة مع تقديم قيمة تنافسية ممتازة. البداية باختبار ميداني صغير ستساعدك في تثبيت الطلب وتأكيد الأرقام قبل التوسع.',
            style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, color: context.textSecondaryColor, height: 1.5),
          ),
        ],
      ),
    );
  }
}
