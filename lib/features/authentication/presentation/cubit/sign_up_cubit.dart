import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final AuthRepository authRepository;

  SignUpCubit({required this.authRepository}) : super(const SignUpState());

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      if (!isClosed) {
        emit(state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'يرجى استكمال جميع البيانات الحقول الإلزامية',
        ));
      }
      return;
    }

    emit(state.copyWith(status: SignUpStatus.loading));
    final result = await authRepository.registerWithEmailAndPassword(
      name: name.trim(),
      email: email.trim(),
      password: password.trim(),
    );

    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        status: SignUpStatus.failure,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: SignUpStatus.success,
        user: user,
      )),
    );
  }
}
