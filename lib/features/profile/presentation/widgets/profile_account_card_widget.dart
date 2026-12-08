import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../../authentication/presentation/cubit/auth_state.dart';

class ProfileAccountCardWidget extends StatelessWidget {
  const ProfileAccountCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthCubit, AuthState, Map<String, String>>(
      selector: (state) {
        if (state is AuthAuthenticatedState) {
          return {
            'name': state.user.displayName ?? 'مستخدم بصيرة',
            'email': state.user.email,
          };
        }
        return {
          'name': 'مستخدم بصيرة',
          'email': 'حساب مفعّل',
        };
      },
      builder: (context, userMap) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.isDarkMode ? const Color(0xFF1E293B) : AppColors.darkCardBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.appBorderColor),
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
                      userMap['name']!,
                      style: AppTextStyles.heading2.copyWith(color: Colors.white, fontSize: 18),
                    ),
                    Text(
                      userMap['email']!,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white70, size: 20),
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
