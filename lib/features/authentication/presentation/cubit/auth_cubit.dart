import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;

  AuthCubit({
    required this.loginUseCase,
    required this.registerUseCase,
  }) : super(AuthInitialState());

  Future<void> login(String email, String password) async {
    emit(AuthLoadingState());
    final result = await loginUseCase(LoginParams(email: email, password: password));
    result.fold(
      (failure) => emit(AuthErrorState(failure.message)),
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> register(String name, String email, String password) async {
    emit(AuthLoadingState());
    final result = await registerUseCase(RegisterParams(name: name, email: email, password: password));
    result.fold(
      (failure) => emit(AuthErrorState(failure.message)),
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }
}
