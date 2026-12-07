import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Animated step indicator: circles connected by lines that fill
/// as the user moves between wizard steps.
class WizardProgressBarWidget extends StatelessWidget {
  final int activeStep;

  const WizardProgressBarWidget({
    super.key,
    required this.activeStep,
  });

  static const int _stepCount = 5;

  @override
  Widget build(BuildContext context) {
    if (activeStep > _stepCount) return const SizedBox.shrink();

    // Respect the system "reduce motion" setting.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final circleDuration =
    reduceMotion ? Duration.zero : const Duration(milliseconds: 300);
    final lineDuration =
    reduceMotion ? Duration.zero : const Duration(milliseconds: 450);

    return Semantics(
      label: 'الخطوة $activeStep من $_stepCount',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < _stepCount; i++) ...[
                _StepCircle(
                  stepNum: i + 1,
                  isDone: i + 1 < activeStep,
                  isCurrent: i + 1 == activeStep,
                  duration: circleDuration,
                ),
                if (i < _stepCount - 1)
                  _StepConnector(
                    filled: activeStep > i + 1,
                    duration: lineDuration,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final int stepNum;
  final bool isDone;
  final bool isCurrent;
  final Duration duration;

  const _StepCircle({
    required this.stepNum,
    required this.isDone,
    required this.isCurrent,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final active = isDone || isCurrent;

    return AnimatedScale(
      scale: isCurrent ? 1.12 : 1.0,
      duration: duration,
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.background,
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
          // Soft glow on the current step (alpha 0 when inactive,
          // so the shadow animates smoothly in and out).
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: isCurrent ? 0.35 : 0),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: isDone
                ? const Icon(
              Icons.check,
              key: ValueKey('done'),
              size: 16,
              color: Colors.white,
            )
                : FittedBox(
              key: ValueKey('step-$stepNum-$isCurrent'),
              child: Text(
                '$stepNum',
                style: TextStyle(
                  color: isCurrent ? Colors.white : AppColors.textMuted,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool filled;
  final Duration duration;

  const _StepConnector({
    required this.filled,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(
          height: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.border),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: filled ? 1 : 0),
                  duration: duration,
                  curve: Curves.easeInOut,
                  builder: (context, value, _) => FractionallySizedBox(
                    // "start" follows the text direction, so in Arabic (RTL)
                    // the line fills from right to left automatically.
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: value,
                    child: const ColoredBox(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}