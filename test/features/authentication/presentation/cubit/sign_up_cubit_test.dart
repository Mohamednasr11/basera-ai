import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/error/failures.dart';
import 'package:bassera_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:bassera_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/sign_up_cubit.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/sign_up_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('SignUpCubit', () {
    late SignUpCubit signUpCubit;
    late MockAuthRepository mockAuthRepository;

    const testUser = UserEntity(uid: 'u-1', email: 'test@example.com', displayName: 'New User');

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      signUpCubit = SignUpCubit(authRepository: mockAuthRepository);
    });

    tearDown(() {
      signUpCubit.close();
    });

    test('initial state has SignUpStatus.initial', () {
      expect(signUpCubit.state, equals(const SignUpState()));
    });

    blocTest<SignUpCubit, SignUpState>(
      'emits SignUpStatus.loading and SignUpStatus.success on valid registration',
      build: () {
        when(() => mockAuthRepository.registerWithEmailAndPassword(
              name: 'New User',
              email: 'test@example.com',
              password: 'password123',
            )).thenAnswer((_) async => const Right(testUser));
        return signUpCubit;
      },
      act: (cubit) => cubit.register(name: 'New User', email: 'test@example.com', password: 'password123'),
      expect: () => [
        const SignUpState(status: SignUpStatus.loading),
        const SignUpState(status: SignUpStatus.success, user: testUser),
      ],
    );

    blocTest<SignUpCubit, SignUpState>(
      'emits SignUpStatus.failure when email already in use',
      build: () {
        when(() => mockAuthRepository.registerWithEmailAndPassword(
              name: 'New User',
              email: 'existing@example.com',
              password: 'password123',
            )).thenAnswer((_) async => const Left(EmailAlreadyInUseFailure('البريد الإلكتروني مسجل بالفعل')));
        return signUpCubit;
      },
      act: (cubit) => cubit.register(name: 'New User', email: 'existing@example.com', password: 'password123'),
      expect: () => [
        const SignUpState(status: SignUpStatus.loading),
        const SignUpState(status: SignUpStatus.failure, errorMessage: 'البريد الإلكتروني مسجل بالفعل'),
      ],
    );
  });
}
