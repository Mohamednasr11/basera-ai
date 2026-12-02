import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

enum SignUpStatus { initial, loading, success, failure }

class SignUpState extends Equatable {
  final SignUpStatus status;
  final UserEntity? user;
  final String errorMessage;

  const SignUpState({
    this.status = SignUpStatus.initial,
    this.user,
    this.errorMessage = '',
  });

  SignUpState copyWith({
    SignUpStatus? status,
    UserEntity? user,
    String? errorMessage,
  }) {
    return SignUpState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
