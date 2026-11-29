import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class NextButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLast;

  const NextButtonWidget({
    required this.onPressed,
    required this.isLast,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x402563EB),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Icon(
            isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }
}