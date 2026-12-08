import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DataModeSelectionWidget extends StatelessWidget {
  final String selectedDataMode;
  final ValueChanged<String> onDataModeSelected;

  const DataModeSelectionWidget({
    super.key,
    required this.selectedDataMode,
    required this.onDataModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: context.isDarkMode ? const Color(0xFF1E3A8A) : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            'مفيش إجابة مثالية',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 8),

        Text(
          'هنساعدك تجمع التقديرات الأساسية',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading1.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: context.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'مش لازم تكون كل المعلومات دقيقة 100%. اختار الطريقة الأنسب ليك، ونقدر نقول "مش عارف" في أي وقت.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.textSecondaryColor,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 24),

        // Option 1: Ready Data
        _buildOptionCard(
          context: context,
          modeKey: 'ready_data',
          title: 'عندي بيانات جاهزة',
          subtitle: 'عندي أسعار منافسين، أو نتائج بحث أقدر أدخلها مباشرة.',
          icon: Icons.business_center_outlined,
          isSelected: selectedDataMode == 'ready_data',
        ),
        const SizedBox(height: 14),

        // Option 2: Collecting Data (Recommended)
        Stack(
          clipBehavior: Clip.none,
          children: [
            _buildOptionCard(
              context: context,
              modeKey: 'collecting',
              title: 'لسه بجمع المعلومات',
              subtitle: 'بصيرة هيشرح كل سؤال، يقترح مصادر ويساعدني أحسب الأرقام.',
              icon: Icons.lightbulb_outline_rounded,
              isSelected: selectedDataMode == 'collecting',
            ),
            Positioned(
              top: -10,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentTeal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'أنسب لو لسه بتدرس الفكرة',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Features List
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _FeatureChip(label: 'أمثلة مخصصة لمجالك'),
            _FeatureChip(label: 'مصادر بحث مقترحة'),
            _FeatureChip(label: 'تقدر تغير أي معلومة'),
          ],
        ),
      ],
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String modeKey,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onDataModeSelected(modeKey),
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
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : context.cardColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : context.appBorderColor,
                ),
              ),
              child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isSelected ? AppColors.primary : context.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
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
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? (context.isDarkMode ? const Color(0xFF1D4ED8) : Colors.white)
                    : (context.isDarkMode ? const Color(0xFF334155) : AppColors.background),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isSelected ? (context.isDarkMode ? Colors.white : AppColors.primary) : context.textSecondaryColor, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final String label;

  const _FeatureChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.accentTeal),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: context.textSecondaryColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
