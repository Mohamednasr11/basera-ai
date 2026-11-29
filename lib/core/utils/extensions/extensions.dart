import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../theme/app_colors.dart';

extension ContextExtensions on BuildContext {
  void showToast(String message, {bool isError = false}) {
    Fluttertoast.cancel();
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor: isError ? Colors.redAccent : AppColors.primary,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  void showSnackBar(String message, {bool isError = false}) {
    showToast(message, isError: isError);
  }
}
