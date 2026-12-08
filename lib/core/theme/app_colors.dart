import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0079FE);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFEFF6FF);

  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkCardBackground = Color(0xFF0F172A);

  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentOrange = Color(0xFFF95B1C);
  static const Color accentTeal = Color(0xFF3A813F);

  static const Color background = Color(0xFFf2f2f2);
  static const Color cardBackground = Colors.white;

  static const Color textPrimary = Color(0xFF090F1F);
  static const Color textSecondary = Color(0x80090F1F);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color border = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFFCBD5E1);
}

extension ThemeContextExtension on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0F172A) : AppColors.background;

  Color get cardColor =>
      isDarkMode ? const Color(0xFF1E293B) : Colors.white;

  Color get textPrimaryColor =>
      isDarkMode ? Colors.white : AppColors.textPrimary;

  Color get textSecondaryColor =>
      isDarkMode ? const Color(0x99FFFFFF) : AppColors.textSecondary;

  Color get appBorderColor =>
      isDarkMode ? const Color(0xFF334155) : AppColors.border;
}
