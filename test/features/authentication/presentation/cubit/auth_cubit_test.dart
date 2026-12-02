import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:bassera_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('AuthCubit', () {
    late AuthCubit authCubit;
    late MockAuthRepository mockAuthRepository;
    late StreamController<UserEntity?> authStreamController;

    const testUser = UserEntity(uid: 'u-1', email: 'test@example.com', displayName: 'User One');

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      authStreamController = StreamController<UserEntity?>();
      when(() => mockAuthRepository.authStateChanges)
          .thenAnswer((_) => authStreamController.stream);

      authCubit = AuthCubit(authRepository: mockAuthRepository);
    });

    tearDown(() {
      authStreamController.close();
      authCubit.close();
    });

    test('initial state is AuthInitialState', () {
      expect(authCubit.state, equals(AuthInitialState()));
    });

    test('emits AuthAuthenticatedState when user is emitted by authStateChanges', () async {
      authStreamController.add(testUser);
      await pumpEventQueue();

      expect(authCubit.state, equals(const AuthAuthenticatedState(testUser)));
    });

    test('emits AuthUnauthenticatedState when null is emitted by authStateChanges', () async {
      authStreamController.add(null);
      await pumpEventQueue();

      expect(authCubit.state, equals(AuthUnauthenticatedState()));
    });
  });
}
