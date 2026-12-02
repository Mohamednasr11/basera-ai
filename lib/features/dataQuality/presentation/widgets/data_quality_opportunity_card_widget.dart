import 'package:flutter/material.dart';

class DataQualityOpportunityCardWidget extends StatelessWidget {
  final String message;

  const DataQualityOpportunityCardWidget({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFD97706), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('فرصة للتحسين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF92400E))),
                const SizedBox(height: 2),
                Text(message, style: const TextStyle(fontSize: 11, color: Color(0xFFB45309))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
