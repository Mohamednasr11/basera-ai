import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../../authentication/presentation/cubit/auth_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _selectedCurrency = 'EGP'; // EGP or USD

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Column(
            children: [
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final badge = (state is AuthAuthenticatedState) ? 'حساب مفعّل' : 'وضع الضيف';
                  return Text(
                    badge,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              Text(
                'الحساب والإعدادات',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dark Blue Promotion Card
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    if (state is AuthAuthenticatedState) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.darkCardBackground,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Color(0xFF065F46),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.user.displayName ?? 'مستخدم بصيرة',
                                    style: AppTextStyles.heading2.copyWith(color: Colors.white, fontSize: 18),
                                  ),
                                  Text(
                                    state.user.email,
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.darkCardBackground,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkCardBackground.withValues(alpha: 0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.cloud_outlined, color: AppColors.accentTeal, size: 30),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'خلي خطتك معاك دايماً',
                            style: AppTextStyles.heading1.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'أنشئ حساب مجاني علشان تحفظ خطتك وتفتحها من أي جهاز وتحمل نسخة PDF.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 18),

                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pushNamed(AppRouter.signUp),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('إنشاء حساب مجاني', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                          const SizedBox(height: 8),

                          TextButton(
                            onPressed: () => Navigator.of(context).pushNamed(AppRouter.login),
                            child: const Text('عندي حساب بالفعل', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Section 1: Project Settings
                Text('إعدادات المشروع', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 10),

                _buildSettingsTile(
                  icon: Icons.storefront_outlined,
                  title: 'مجال المشروع',
                  subtitle: 'متجر لياقة بدنية',
                  onTap: () {},
                ),
                const SizedBox(height: 10),

                _buildSettingsTile(
                  icon: Icons.track_changes_rounded,
                  title: 'أهدافك',
                  subtitle: '3 أهداف مختارة',
                  onTap: () {},
                ),
                const SizedBox(height: 10),

                _buildSettingsTile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'العملة',
                  subtitle: _selectedCurrency == 'EGP' ? 'الجنيه المصري (ج.م)' : 'الدولار الأمريكي (\$)',
                  onTap: () {
                    setState(() {
                      _selectedCurrency = _selectedCurrency == 'EGP' ? 'USD' : 'EGP';
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Section 2: Support & Privacy
                Text('الدعم والخصوصية', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 10),

                _buildSettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'المساعدة والأئسلة الشائعة',
                  subtitle: 'شروحات ونصائح لاستخدام بصيرة',
                  onTap: () {},
                ),
                const SizedBox(height: 10),

                _buildSettingsTile(
                  icon: Icons.shield_outlined,
                  title: 'الخصوصية وحماية البيانات',
                  subtitle: 'كيف نحمي بيانات خطتك وأفكارك',
                  onTap: () {},
                ),
                const SizedBox(height: 32),

                // App Version Footer
                Center(
                  child: Text(
                    'بصيرة • الإصدار 1.0.0',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(color: Color(0xFFEFF6FF), shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AppColors.textMuted),
      ),
    );
  }
}
