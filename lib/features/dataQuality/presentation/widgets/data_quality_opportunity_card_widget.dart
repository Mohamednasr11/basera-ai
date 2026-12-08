import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DataQualityOpportunityCardWidget extends StatelessWidget {
  final String message;

  const DataQualityOpportunityCardWidget({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = context.isDarkMode ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
    final borderColor = context.isDarkMode ? const Color(0xFFB45309) : const Color(0xFFFCD34D);
    final titleColor = context.isDarkMode ? const Color(0xFFFDE68A) : const Color(0xFF92400E);
    final textColor = context.isDarkMode ? const Color(0xFFFBBF24) : const Color(0xFFB45309);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: titleColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('فرصة للتحسين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: titleColor)),
                const SizedBox(height: 2),
                Text(message, style: TextStyle(fontSize: 11, color: textColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
