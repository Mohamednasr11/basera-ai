import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

class AssistantModalWidget extends StatelessWidget {
  final String title;
  final List<String> steps;
  final List<String> resources;
  final String practicalExample;

  const AssistantModalWidget({
    super.key,
    required this.title,
    required this.steps,
    required this.resources,
    required this.practicalExample,
  });

  static void show(
    BuildContext context, {
    required String title,
    required List<String> steps,
    required List<String> resources,
    required String practicalExample,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AssistantModalWidget(
        title: title,
        steps: steps,
        resources: resources,
        practicalExample: practicalExample,
      ),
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
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? const Color(0xFF78350F) : const Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.lightbulb_outline_rounded, color: context.isDarkMode ? const Color(0xFFFBBF24) : const Color(0xFFD97706), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('مساعد البحث', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11)),
                          Text(title, style: AppTextStyles.heading2.copyWith(fontSize: 18, fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...List.generate(steps.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            steps[index],
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, color: context.textPrimaryColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                if (resources.isNotEmpty) ...[
                  Text('مصادر تقدر تستخدمها:', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 12, color: context.textPrimaryColor)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: resources.map((r) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: context.backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.appBorderColor),
                      ),
                      child: Text(r, style: TextStyle(fontSize: 11, color: context.textSecondaryColor)),
                    )).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.isDarkMode ? const Color(0xFF059669) : const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مثال عملي:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: context.isDarkMode ? const Color(0xFF34D399) : const Color(0xFF15803D))),
                      const SizedBox(height: 4),
                      Text(practicalExample, style: TextStyle(fontSize: 12, color: context.isDarkMode ? Colors.white : const Color(0xFF166534))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'فهمت، نكمل',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
