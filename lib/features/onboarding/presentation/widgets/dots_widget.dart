import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/onboarding_data.dart';

class DotsWidget extends StatelessWidget {
  final int currentIndex;

  const DotsWidget({
    required this.currentIndex,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final int totalSlides = OnboardingData.slides.length;
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        totalSlides,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: currentIndex == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: currentIndex == index
                ? AppColors.primary
                : AppColors.inputBorder,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
