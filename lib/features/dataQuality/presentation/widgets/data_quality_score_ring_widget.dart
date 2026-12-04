import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DataQualityScoreRingWidget extends StatelessWidget {
  final int score;

  const DataQualityScoreRingWidget({
    super.key,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = (constraints.maxWidth * 0.4).clamp(100.0, 140.0);
            return SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: size - 10,
                    height: size - 10,
                    child: CircularProgressIndicator(
                      value: score / 100,
                      strokeWidth: size * 0.08,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$score%',
                        style: AppTextStyles.heading1.copyWith(
                          fontSize: size * 0.22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'درجة البيانات',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
