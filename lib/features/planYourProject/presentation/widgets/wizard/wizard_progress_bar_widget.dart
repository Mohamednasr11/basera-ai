import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class WizardProgressBarWidget extends StatelessWidget {
  final int activeStep;

  const WizardProgressBarWidget({
    super.key,
    required this.activeStep,
  });

  @override
  Widget build(BuildContext context) {
    if (activeStep > 5) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(5, (index) {
          final stepNum = index + 1;
          final isDone = stepNum < activeStep;
          final isCurrent = stepNum == activeStep;
          return Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isCurrent || isDone ? AppColors.primary : AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: isCurrent || isDone ? AppColors.primary : AppColors.border),
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : Text(
                      '$stepNum',
                      style: TextStyle(
                        color: isCurrent ? Colors.white : AppColors.textMuted,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
            ),
          );
        }),
      ),
    );
  }
}
