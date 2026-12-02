import 'package:flutter/material.dart';

/// Breakpoints defined once for the whole app.
abstract final class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 1024;
}

enum ScreenType { mobile, tablet, desktop }

/// Responsive helpers based on screen size.
/// For widgets whose layout depends on their own available space,
/// use [LayoutBuilder] with [Responsive.fromWidth] instead.
abstract final class Responsive {
  static ScreenType fromWidth(double width) {
    if (width < Breakpoints.mobile) return ScreenType.mobile;
    if (width < Breakpoints.tablet) return ScreenType.tablet;
    return ScreenType.desktop;
  }

  static ScreenType of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenType.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == ScreenType.tablet;

  static bool isDesktop(BuildContext context) =>
      of(context) == ScreenType.desktop;

  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  /// Pick a value per screen type, e.g. number of grid columns.
  static T value<T>(
      BuildContext context, {
        required T mobile,
        T? tablet,
        T? desktop,
      }) {
    return switch (of(context)) {
      ScreenType.mobile => mobile,
      ScreenType.tablet => tablet ?? mobile,
      ScreenType.desktop => desktop ?? tablet ?? mobile,
    };
  }
}