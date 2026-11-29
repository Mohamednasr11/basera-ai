import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/onboarding_data.dart';
import '../../models/onboarding_slide_model.dart';
import 'middle_illustration_widget.dart';

class PageViewWidget extends StatelessWidget {
  final PageController controller;
  final ValueChanged<int> onPageChanged;

  const PageViewWidget({
    required this.controller,
    required this.onPageChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const List<OnboardingSlide> slides = OnboardingData.slides;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: PageView.builder(
        controller: controller,
        itemCount: slides.length,
        onPageChanged: onPageChanged,
        itemBuilder: (context, index) {
          final slide = slides[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MiddleIllustrationWidget(slide: slide),
                const SizedBox(height: 50),
                Text(
                  slide.tag,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading1.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  slide.subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
