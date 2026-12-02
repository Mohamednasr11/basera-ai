import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository authRepository;

  LoginCubit({required this.authRepository}) : super(const LoginState());

  Future<void> login({required String email, required String password}) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      if (!isClosed) {
        emit(state.copyWith(
          status: LoginStatus.failure,
          errorMessage: 'يرجى إدخال البريد الإلكتروني وكلمة المرور',
        ));
      }
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));
    final result = await authRepository.loginWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: LoginStatus.success,
        user: user,
      )),
    );
  }
}
