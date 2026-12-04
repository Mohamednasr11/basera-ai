import 'package:flutter/material.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_header_widget.dart';
import '../widgets/auth_terms_widget.dart';
import '../widgets/auth_toggle_link_widget.dart';
import '../widgets/login_form_widget.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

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
                  badgeText: 'أهلاً بعودتك',
                  title: 'ادخل على حسابك',
                  subtitle: 'هترجع لنفس خطتك مباشرة بعد تسجيل الدخول.',
                ),
                const SizedBox(height: 32),

                const LoginFormWidget(),
                const SizedBox(height: 20),

                AuthToggleLinkWidget(
                  promptText: 'معندكش حساب؟ ',
                  actionText: 'إنشاء حساب',
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed(AppRouter.signUp);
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
