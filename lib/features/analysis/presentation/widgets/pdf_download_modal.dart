import 'package:flutter/material.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

class PdfDownloadModal extends StatelessWidget {
  final VoidCallback onDownloadConfirmed;

  const PdfDownloadModal({
    super.key,
    required this.onDownloadConfirmed,
  });

  static void show(BuildContext context, {required VoidCallback onDownloadConfirmed}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PdfDownloadModal(onDownloadConfirmed: onDownloadConfirmed),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.appBorderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Top Icon Badge
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.download_rounded, color: AppColors.primary, size: 30),
            ),
            const SizedBox(height: 16),

            Text(
              'خطتك جاهزة!',
              style: AppTextStyles.heading1.copyWith(fontSize: 22, fontWeight: FontWeight.bold, color: context.textPrimaryColor),
            ),
            const SizedBox(height: 6),
            Text(
              'علشان تحفظ خطة العمل بصيغة PDF وتحتفظ بنسخة منها، اعمل حساب مجاني.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: context.textSecondaryColor, fontSize: 13),
            ),
            const SizedBox(height: 16),

            // Info Check Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.isDarkMode ? const Color(0xFF059669) : const Color(0xFFBBF7D0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_rounded, size: 16, color: context.isDarkMode ? const Color(0xFF34D399) : const Color(0xFF166534)),
                  const SizedBox(width: 8),
                  Text(
                    'خطتك محفوظة على الجهاز ومش هتفقد أي بيانات',
                    style: TextStyle(color: context.isDarkMode ? Colors.white : const Color(0xFF15803D), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            AppButton(
              text: 'إنشاء حساب وتحميل',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRouter.signUp);
              },
            ),
            const SizedBox(height: 10),

            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRouter.login);
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('عندي حساب بالفعل', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            ),
            const SizedBox(height: 10),

            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDownloadConfirmed();
              },
              child: const Text('الاستمرار في عرض الخطة', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
