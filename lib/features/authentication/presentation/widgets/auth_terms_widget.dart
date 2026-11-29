import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AuthTermsWidget extends StatelessWidget {
  final String text;

  const AuthTermsWidget({
    super.key,
    this.text = 'بالمتابعة أنت توافق على شروط الاستخدام وسياسة الخصوصية.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMedium.copyWith(
          fontSize: 11,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
