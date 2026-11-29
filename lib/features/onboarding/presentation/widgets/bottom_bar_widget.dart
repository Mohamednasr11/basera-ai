import 'package:flutter/material.dart';
import 'dots_widget.dart';
import 'next_button_widget.dart';

class BottomBarWidget extends StatelessWidget {
  final int currentIndex;
  final int totalSlides;
  final VoidCallback onNextPressed;

  const BottomBarWidget({
    required this.currentIndex,
    required this.totalSlides,
    required this.onNextPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLast = currentIndex == totalSlides - 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          const SizedBox(width: 16),
          DotsWidget(currentIndex: currentIndex),
          const Spacer(),
          NextButtonWidget(
            onPressed: onNextPressed,
            isLast: isLast,
          ),

        ],
      ),
    );
  }
}
