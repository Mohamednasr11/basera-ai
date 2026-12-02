import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ResultsHeroCardWidget extends StatelessWidget {
  final String predictionText;

  const ResultsHeroCardWidget({
    super.key,
    required this.predictionText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.darkCardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkCardBackground.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.power_settings_new_rounded, color: AppColors.accentTeal, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            'قراءة الفرصة بناءً على مدخلاتك',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            predictionText.isNotEmpty ? predictionText : 'واعدة مبدئياً',
            style: AppTextStyles.heading1.copyWith(color: AppColors.accentTeal, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'قراءة إيجابية وليست احتمال. نتائج قوة الاستنتاج مرتبطة بجودة بياناتك.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
