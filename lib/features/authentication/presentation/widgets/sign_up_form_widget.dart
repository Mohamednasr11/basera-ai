import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/sign_up_cubit.dart';
import '../cubit/sign_up_state.dart';

class SignUpFormWidget extends StatelessWidget {
  final VoidCallback? onSuccess;

  const SignUpFormWidget({
    super.key,
    this.onSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignUpCubit>(
      create: (_) => sl<SignUpCubit>(),
      child: _SignUpFormView(onSuccess: onSuccess),
    );
  }
}

class _SignUpFormView extends StatefulWidget {
  final VoidCallback? onSuccess;

  const _SignUpFormView({this.onSuccess});

  @override
  State<_SignUpFormView> createState() => _SignUpFormViewState();
}

class _SignUpFormViewState extends State<_SignUpFormView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRegisterSubmitted() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      context.read<SignUpCubit>().register(
        name: name,
        email: email,
        password: password,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'الاسم',
            hint: 'اكتب اسمك',
            controller: _nameController,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى كتابة الاسم';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          AppTextField(
            label: 'البريد الإلكتروني',
            hint: 'name@example.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى كتابة البريد الإلكتروني';
              }
              final emailRegExp = RegExp(
                r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
              );
              if (!emailRegExp.hasMatch(value.trim())) {
                return 'يرجى إدخال بريد إلكتروني صحيح';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          AppTextField(
            label: 'كلمة المرور',
            hint: '8 حروف على الأقل',
            controller: _passwordController,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textMuted,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى إدخال كلمة المرور';
              }
              if (value.trim().length < 8) {
                return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),

          BlocConsumer<SignUpCubit, SignUpState>(
            listener: (context, state) {
              if (state.status == SignUpStatus.success) {
                ShowToast.showToastSuccessTop(
                  message: 'تم إنشاء الحساب بنجاح! يرجى تسجيل الدخول بكتابة بياناتك',
                  context: context,
                );
                if (widget.onSuccess != null) {
                  widget.onSuccess!();
                } else {
                  Navigator.of(context).pushReplacementNamed(AppRouter.login);
                }
              } else if (state.status == SignUpStatus.failure) {
                ShowToast.showToastErrorTop(
                  message: state.errorMessage,
                  context: context,
                );
              }
            },
            builder: (context, state) {
              return AppButton(
                text: 'إنشاء الحساب ',
                isLoading: state.status == SignUpStatus.loading,
                onPressed: _onRegisterSubmitted,
              );
            },
          ),
        ],
      ),
    );
  }
}
