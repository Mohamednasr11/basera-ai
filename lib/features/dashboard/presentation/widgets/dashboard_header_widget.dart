import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/pull_cord_lamp_toggle.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../../authentication/presentation/cubit/auth_state.dart';

class DashboardHeaderWidget extends StatelessWidget {
  const DashboardHeaderWidget({super.key});

  Widget _buildLampToggle() {
    if (!sl.isRegistered<ThemeCubit>()) {
      return const SizedBox.shrink();
    }
    final themeCubit = sl<ThemeCubit>();
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: themeCubit,
      builder: (context, themeMode) {
        final isDark = themeMode == ThemeMode.dark;
        return PullCordLampToggle(
          isDark: isDark,
          onToggle: () => themeCubit.toggleTheme(),
          width: 70,
          height: 90,
          shadeColor: isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
          glowColor: const Color(0xFFF59E0B),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthCubit, AuthState, String>(
      selector: (state) {
        if (state is AuthAuthenticatedState) {
          return state.user.displayName ?? 'يا بطل';
        }
        return 'يا بطل';
      },
      builder: (context, userName) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'صباح الخير، ',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: context.textSecondaryColor
                            ),
                          ),
                          TextSpan(
                            text: userName,
                            style: AppTextStyles.userNameStyle.copyWith(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'جاهز تدرس فكرتك؟',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heading1.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildLampToggle(),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
