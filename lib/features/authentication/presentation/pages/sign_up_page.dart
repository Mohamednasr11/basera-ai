import 'package:flutter/material.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_header_widget.dart';
import '../widgets/auth_terms_widget.dart';
import '../widgets/auth_toggle_link_widget.dart';
import '../widgets/sign_up_form_widget.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 500,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthHeaderWidget(
                  badgeText: 'خطوة واحدة وتكمل',
                  title: 'احتفظ بخطتك بأمان',
                  subtitle: 'هترجع لنفس خطتك مباشرة بعد إنشاء الحساب.',
                ),
                const SizedBox(height: 32),

                const SignUpFormWidget(),
                const SizedBox(height: 20),

                AuthToggleLinkWidget(
                  promptText: 'عندك حساب بالفعل؟ ',
                  actionText: 'تسجيل الدخول',
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed('/login');
                  },
                ),
                const SizedBox(height: 24),

                const AuthTermsWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
