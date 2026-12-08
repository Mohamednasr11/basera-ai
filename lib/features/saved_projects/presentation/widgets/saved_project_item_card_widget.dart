import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class SavedProjectItemCardWidget extends StatelessWidget {
  final String id;
  final String name;
  final String field;
  final String status;
  final String updatedText;
  final VoidCallback onDelete;
  final VoidCallback onTapAction;

  const SavedProjectItemCardWidget({
    super.key,
    required this.id,
    required this.name,
    required this.field,
    required this.status,
    required this.updatedText,
    required this.onDelete,
    required this.onTapAction,
  });

  @override
  Widget build(BuildContext context) {
    final isAnalyzed = status == 'analyzed';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isAnalyzed
                      ? (context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5))
                      : (context.isDarkMode ? const Color(0xFF78350F) : const Color(0xFFFEF3C7)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isAnalyzed ? 'محللة' : 'مسودة محلية',
                  style: TextStyle(
                    color: isAnalyzed
                        ? (context.isDarkMode ? const Color(0xFF34D399) : const Color(0xFF047857))
                        : (context.isDarkMode ? const Color(0xFFFBBF24) : const Color(0xFFB45309)),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.description_outlined, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, fontSize: 16, color: context.textPrimaryColor),
                    ),
                    Text(
                      field,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: context.textSecondaryColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: context.appBorderColor),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  updatedText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
              TextButton.icon(
                onPressed: onTapAction,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: Text(
                  isAnalyzed ? 'عرض التقرير' : 'استكمال الخطة',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
