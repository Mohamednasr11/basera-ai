import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ResultsHeroCardWidget extends StatelessWidget {
  final String predictionText;
  final double? modelScore;
  final String? disclaimer;
  final bool isCountryWarning;
  final List<String> defaultsApplied;

  const ResultsHeroCardWidget({
    super.key,
    required this.predictionText,
    this.modelScore,
    this.disclaimer,
    this.isCountryWarning = false,
    this.defaultsApplied = const [],
  });

  String get _displayPrediction {
    if (predictionText == 'Likely to Succeed') {
      return 'مؤشر النموذج: احتمال مرجعي للنجاح';
    } else if (predictionText == 'Unlikely to Succeed') {
      return 'مؤشر النموذج: احتمال مرجعي للفشل';
    }
    return predictionText.isNotEmpty ? predictionText : 'مؤشر النموذج: احتمال مرجعي للنجاح';
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDisclaimer = disclaimer ?? 'الدرجة غير معايرة وليست نسبة نجاح مؤكدة.';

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
            child: const Icon(Icons.analytics_outlined, color: AppColors.accentTeal, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            'نتيجة التقييم المرجعي (نموذج Logistic Regression v2.0.0)',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 6),
          Text(
            _displayPrediction,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading1.copyWith(
              color: predictionText == 'Unlikely to Succeed' ? const Color(0xFFEF4444) : AppColors.accentTeal,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (modelScore != null) ...[
            const SizedBox(height: 8),
            Text(
              'مؤشر الدرجة المرجعية: ${modelScore!.toStringAsFixed(6)} (غير معاير)',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
          if (isCountryWarning) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'تنبيه: الدولة المختارة خارج نطاق بيانات التدريب المباشرة',
                style: TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: Text(
              effectiveDisclaimer,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70, fontSize: 11, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
