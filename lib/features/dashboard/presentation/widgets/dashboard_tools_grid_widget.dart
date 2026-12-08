import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DashboardToolsGridWidget extends StatelessWidget {
  final VoidCallback onStartNewWizard;

  const DashboardToolsGridWidget({
    super.key,
    required this.onStartNewWizard,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'أدوات بصيرة',
          style: AppTextStyles.heading2.copyWith(fontSize: 18, color: context.textPrimaryColor),
        ),
        const SizedBox(height: 4),
        Text(
          'كل اللي تحتاجه في مكان واحد',
          style: AppTextStyles.bodyMedium.copyWith(fontSize: 12, color: context.textSecondaryColor),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildToolCard(
                context: context,
                title: 'خطة العمل',
                subtitle: 'ابن خطتك خطوة بخطوة',
                icon: Icons.description_outlined,
                iconBg: context.isDarkMode ? const Color(0xFF1E3A8A) : AppColors.primaryLight,
                iconColor: AppColors.primary,
                onTap: onStartNewWizard,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildToolCard(
                context: context,
                title: 'تحليل السوق',
                subtitle: 'افهم الفرص والمنافسين',
                icon: Icons.bar_chart_rounded,
                iconBg: context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFE0F2FE),
                iconColor: AppColors.accentTeal,
                onTap: onStartNewWizard,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToolCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.appBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.textSecondaryColor,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
