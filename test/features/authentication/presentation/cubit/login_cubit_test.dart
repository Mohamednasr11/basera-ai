import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/error/failures.dart';
import 'package:bassera_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:bassera_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/login_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('LoginCubit', () {
    late LoginCubit loginCubit;
    late MockAuthRepository mockAuthRepository;

    const testUser = UserEntity(uid: 'u-1', email: 'test@example.com', displayName: 'User One');

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      loginCubit = LoginCubit(authRepository: mockAuthRepository);
    });

    tearDown(() {
      loginCubit.close();
    });

    test('initial state has LoginStatus.initial', () {
      expect(loginCubit.state, equals(const LoginState()));
    });

    blocTest<LoginCubit, LoginState>(
      'emits LoginStatus.loading and LoginStatus.success on valid login',
      build: () {
        when(() => mockAuthRepository.loginWithEmailAndPassword(
              email: 'test@example.com',
              password: 'password123',
            )).thenAnswer((_) async => const Right(testUser));
        return loginCubit;
      },
      act: (cubit) => cubit.login(email: 'test@example.com', password: 'password123'),
      expect: () => [
        const LoginState(status: LoginStatus.loading),
        const LoginState(status: LoginStatus.success, user: testUser),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits LoginStatus.failure when login fails with InvalidCredentialsFailure',
      build: () {
        when(() => mockAuthRepository.loginWithEmailAndPassword(
              email: 'wrong@example.com',
              password: 'wrongpassword',
            )).thenAnswer((_) async => const Left(InvalidCredentialsFailure('بيانات الدخول غير صحيحة')));
        return loginCubit;
      },
      act: (cubit) => cubit.login(email: 'wrong@example.com', password: 'wrongpassword'),
      expect: () => [
        const LoginState(status: LoginStatus.loading),
        const LoginState(status: LoginStatus.failure, errorMessage: 'بيانات الدخول غير صحيحة'),
      ],
    );
  });
}
