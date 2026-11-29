import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class SignUpFormWidget extends StatefulWidget {
  final VoidCallback? onSuccess;

  const SignUpFormWidget({
    super.key,
    this.onSuccess,
  });

  @override
  State<SignUpFormWidget> createState() => _SignUpFormWidgetState();
}

class _SignUpFormWidgetState extends State<SignUpFormWidget> {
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
      context.read<AuthCubit>().register(name, email, password);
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

          BlocConsumer<AuthCubit, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticatedState) {
                ShowToast.showToastSuccessTop(
                  message:
                      'تم إنشاء الحساب بنجاح! أهلاً بك ${state.user.displayName ?? ""}',
                  context: context,
                );
                if (widget.onSuccess != null) {
                  widget.onSuccess!();
                } else {
                  Navigator.of(context).pushReplacementNamed('/dashboard');
                }
              } else if (state is AuthErrorState) {
                ShowToast.showToastErrorTop(
                  message: state.message,
                  context: context,
                );
              }
            },
            builder: (context, state) {
              return AppButton(
                text: 'إنشاء الحساب ',
                isLoading: state is AuthLoadingState,
                onPressed: _onRegisterSubmitted,
              );
            },
          ),
        ],
      ),
    );
  }
}
