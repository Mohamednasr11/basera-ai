import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class OnboardingHeaderWidget extends StatelessWidget {
  final VoidCallback onSkip;

  const OnboardingHeaderWidget({required this.onSkip, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onSkip,
            behavior: HitTestBehavior.opaque,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'تخطي',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.accentGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
