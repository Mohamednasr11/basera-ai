import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/field_catalog_helper.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../../authentication/presentation/cubit/auth_state.dart';
import '../../../saved_projects/presentation/cubit/saved_projects_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/profile_account_card_widget.dart';
import '../widgets/profile_settings_tile_widget.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (_) => ProfileCubit(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Column(
            children: [
              BlocSelector<AuthCubit, AuthState, String>(
                selector: (state) {
                  if (state is AuthAuthenticatedState) {
                    return 'حساب مفعّل';
                  }
                  return 'الحساب الشخصي';
                },
                builder: (context, badge) {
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
                  color: context.textPrimaryColor,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: ResponsiveBody(
            maxWidth: 840,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ProfileAccountCardWidget(),
                  const SizedBox(height: 24),

                  Text(
                    'إعدادات المشروع',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),

                  BlocSelector<SavedProjectsCubit, SavedProjectsState, String>(
                    selector: (state) {
                      if (state is SavedProjectsLoadedState && state.projects.isNotEmpty) {
                        return FieldCatalogHelper.getFieldTitle(state.projects.first.fieldId);
                      }
                      return 'لم يحدد بعد';
                    },
                    builder: (context, fieldTitle) {
                      return ProfileSettingsTileWidget(
                        icon: Icons.storefront_outlined,
                        title: 'مجال المشروع',
                        subtitle: fieldTitle,
                        onTap: () {},
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  ProfileSettingsTileWidget(
                    icon: Icons.track_changes_rounded,
                    title: 'أهدافك',
                    subtitle: '3 أهداف مختارة',
                    onTap: () {},
                  ),
                  const SizedBox(height: 10),

                  BlocSelector<ProfileCubit, ProfileState, String>(
                    selector: (s) => s.selectedCurrency,
                    builder: (context, currency) {
                      return ProfileSettingsTileWidget(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'العملة',
                        subtitle: currency == 'EGP' ? 'الجنيه المصري (ج.م)' : 'الدولار الأمريكي (\$)',
                        onTap: () => context.read<ProfileCubit>().toggleCurrency(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'الدعم والخصوصية',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),

                  ProfileSettingsTileWidget(
                    icon: Icons.help_outline_rounded,
                    title: 'المساعدة والأئسلة الشائعة',
                    subtitle: 'شروحات ونصائح لاستخدام بصيرة',
                    onTap: () {},
                  ),
                  const SizedBox(height: 10),

                  ProfileSettingsTileWidget(
                    icon: Icons.shield_outlined,
                    title: 'الخصوصية وحماية البيانات',
                    subtitle: 'كيف نحمي بيانات خطتك وأفكارك',
                    onTap: () {},
                  ),
                  const SizedBox(height: 32),

                  Center(
                    child: Text(
                      'بصيرة • الإصدار 2.0.0',
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
