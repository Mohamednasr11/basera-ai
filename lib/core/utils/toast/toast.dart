import 'package:bassera_ai/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';

class ShowToast {
  static void showToastErrorTop({
    required String message,
    required BuildContext context,
    int? seconds,
  }) =>
      _showFToast(
        message: message,
        context: context,
        backgroundColor: Colors.red,
        seconds: seconds,
      );

  static void showToastSuccessTop({
    required String message,
    required BuildContext context,
    int? seconds,
  }) =>
      _showFToast(
        message: message,
        context: context,
        backgroundColor: AppColors.accentGreen,
        seconds: seconds,
      );

  static void _showFToast({
    required String message,
    required BuildContext context,
    required Color backgroundColor,
    int? seconds,
  }) {
    final _ = FToast()
      ..init(context)
      ..showToast(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          margin: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: backgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.background,
              fontSize: 16,
              fontFamily: GoogleFonts.tajawal().fontFamily,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        gravity: ToastGravity.TOP,
        toastDuration: Duration(seconds: seconds ?? 3),
      );
  }
}
