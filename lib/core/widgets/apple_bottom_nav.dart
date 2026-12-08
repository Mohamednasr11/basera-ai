import 'dart:ui';

import 'package:cupertino_native/cupertino_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

import '../theme/app_colors.dart';

class AppleNavItem {
  const AppleNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.sfSymbolName,
    this.lottieAsset,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? sfSymbolName;
  final String? lottieAsset;
}

/// Floating glass bottom navigation with a sliding pill indicator.
/// Pass the PageView's [controller] so the pill follows the finger
/// while the user swipes between pages.
class AppleBottomNav extends StatelessWidget {
  const AppleBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.controller,
    this.backgroundColor,
    this.useNativeOnIOS = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppleNavItem> items;
  final PageController? controller;
  final Color? backgroundColor;

  /// Native iOS tab bar. Off by default so the look is identical everywhere.
  final bool useNativeOnIOS;

  static const double _barHeight = 68;
  static const double _outerMargin = 12;
  static const double _maxWidth = 420;

  static double contentClearance(BuildContext context) =>
      _barHeight + _outerMargin + 8 + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    assert(items.length >= 2 && items.length <= 5);
    assert(currentIndex >= 0 && currentIndex < items.length);

    if (useNativeOnIOS &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS) {
      return CNTabBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          for (final item in items)
            CNTabBarItem(
              label: item.label,
              icon: CNSymbol(item.sfSymbolName ?? 'circle'),
            ),
        ],
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = backgroundColor ??
        (isDark ? const Color(0xFF1E293B) : Colors.white);
    final borderColor =
    isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final inactive = isDark ? Colors.white60 : const Color(0xFF64748B);

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, _outerMargin),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: _barHeight,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: barColor.withValues(alpha: isDark ? 0.88 : 0.85),
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.10),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: _SlidingPill(
                            count: items.length,
                            index: currentIndex,
                            controller: controller,
                          ),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Expanded(
                                child: _NavButton(
                                  item: items[i],
                                  selected: i == currentIndex,
                                  inactiveColor: inactive,
                                  onTap: () {
                                    if (i == currentIndex) return;
                                    HapticFeedback.selectionClick();
                                    onTap(i);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The highlighted pill. Follows the PageController position if given,
/// otherwise animates between indexes. Works in RTL automatically.
class _SlidingPill extends StatelessWidget {
  const _SlidingPill({
    required this.count,
    required this.index,
    required this.controller,
  });

  final int count;
  final int index;
  final PageController? controller;

  double _page(PageController c) {
    if (!c.hasClients || !c.position.haveDimensions) return index.toDouble();
    return (c.page ?? index.toDouble()).clamp(0.0, count - 1.0);
  }

  Widget _pill(double position) {
    final x = count == 1 ? 0.0 : -1 + 2 * position / (count - 1);
    return Align(
      alignment: AlignmentDirectional(x, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / count,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c != null) {
      return AnimatedBuilder(
        animation: c,
        builder: (_, _) => _pill(_page(c)),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: index.toDouble()),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => _pill(value),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.inactiveColor,
    required this.onTap,
  });

  final AppleNavItem item;
  final bool selected;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: selected ? Colors.white : inactiveColor),
          duration: const Duration(milliseconds: 220),
          builder: (context, color, _) {
            final fg = color ?? inactiveColor;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 26,
                  height: 26,
                  child: _NavIcon(item: item, selected: selected, color: fg),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.item,
    required this.selected,
    required this.color,
  });

  final AppleNavItem item;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      selected ? item.selectedIcon : item.icon,
      color: color,
      size: 24,
    );

    final asset = item.lottieAsset;
    if (asset == null) return fallback;

    return Lottie.asset(
      asset,
      key: ValueKey(selected),
      fit: BoxFit.contain,
      animate: selected,
      repeat: false,
      delegates: LottieDelegates(
        values: [
          ValueDelegate.colorFilter(
            const ['**'],
            value: ColorFilter.mode(color, BlendMode.srcATop),
          ),
        ],
      ),
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}