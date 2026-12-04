import 'dart:ui';

import 'package:cupertino_native/cupertino_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

import '../constants/app_colors.dart';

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

/// Floating dark frosted-glass bottom navigation.
class AppleBottomNav extends StatelessWidget {
  const AppleBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor = const Color(0xFF0F172A),
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppleNavItem> items;
  final Color backgroundColor;

  static const double _barHeight = 68;
  static const double _outerMargin = 12;
  static const double _maxWidth = 420;

  /// Bottom space scrollable content needs when Scaffold.extendBody is true.
  static double contentClearance(BuildContext context) =>
      _barHeight + _outerMargin + 8 + MediaQuery.paddingOf(context).bottom;

  bool get _useNativeBar =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    assert(items.length >= 2 && items.length <= 5);
    assert(currentIndex >= 0 && currentIndex < items.length);

    if (_useNativeBar) {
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
                    // Dark and mostly opaque: text is always readable,
                    // the blur only adds a subtle glass feel.
                    color: backgroundColor.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: _NavButton(
                              item: items[i],
                              selected: i == currentIndex,
                              onTap: () {
                                if (i == currentIndex) return;
                                HapticFeedback.selectionClick();
                                onTap(i);
                              },
                            ),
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

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppleNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Colors.white60;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.85)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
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
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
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
      // Force one color on every layer so all icons look consistent.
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