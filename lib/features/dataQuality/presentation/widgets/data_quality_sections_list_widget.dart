import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DataQualitySectionsListWidget extends StatelessWidget {
  final Map<String, int> sections;

  const DataQualitySectionsListWidget({
    super.key,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildSectionBar('بيانات المنتج', sections['product'] ?? 100, const Color(0xFF10B981)),
          const SizedBox(height: 14),
          _buildSectionBar('التسعير والتكلفة', sections['pricing'] ?? 40, AppColors.primary),
          const SizedBox(height: 14),
          _buildSectionBar('بحث السوق', sections['market_research'] ?? 36, const Color(0xFFF59E0B)),
          const SizedBox(height: 14),
          _buildSectionBar('التحقق من العملاء', sections['validation'] ?? 20, const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildSectionBar(String title, int percent, Color barColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: 8),
            Text('$percent%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 6,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
