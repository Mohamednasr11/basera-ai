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
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الملخص التنفيذي', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('فرصة واضحة في سوق نشط', style: AppTextStyles.heading2.copyWith(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(
            'يستهدف مشروع معداتك شريحة كل ما هو له متعلق بمجال الجيم بحل يتميز بمستخلص من مواد طبيعية. البداية باختبار صغير ستساعدك تثبت الطلب قبل التوسع.',
            style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }
}
