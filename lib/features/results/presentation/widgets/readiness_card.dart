import 'package:flutter/material.dart';

class ReadinessCard extends StatelessWidget {
  final int score;

  const ReadinessCard({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('مؤشر جودة البيانات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('$score%', style: const TextStyle(color: Color(0xFF2563EB), fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
