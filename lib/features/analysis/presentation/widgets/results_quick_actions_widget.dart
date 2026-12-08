import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ResultsQuickActionsWidget extends StatelessWidget {
  final VoidCallback onDownloadPdf;

  const ResultsQuickActionsWidget({
    super.key,
    required this.onDownloadPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appBorderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: onDownloadPdf,
            icon: const Icon(Icons.file_download_outlined, size: 18, color: AppColors.primary),
            label: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('تحميل PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                Text('يتطلب حساب', style: TextStyle(fontSize: 9, color: AppColors.textMuted)),
              ],
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }
}
