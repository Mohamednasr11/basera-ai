import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:bassera_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/sign_up_cubit.dart';
import 'package:bassera_ai/features/authentication/presentation/pages/login_page.dart';
import 'package:bassera_ai/features/authentication/presentation/pages/sign_up_page.dart';
import 'package:bassera_ai/core/di/injection_container.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() async {
    mockAuthRepository = MockAuthRepository();
    when(() => mockAuthRepository.authStateChanges)
        .thenAnswer((_) => Stream<UserEntity?>.value(null));

    if (!sl.isRegistered<AuthCubit>()) {
      sl.registerFactory<AuthCubit>(() => AuthCubit(authRepository: mockAuthRepository));
    }
    if (!sl.isRegistered<LoginCubit>()) {
      sl.registerFactory<LoginCubit>(() => LoginCubit(authRepository: mockAuthRepository));
    }
    if (!sl.isRegistered<SignUpCubit>()) {
      sl.registerFactory<SignUpCubit>(() => SignUpCubit(authRepository: mockAuthRepository));
    }
  });

  Widget buildTestableWidget(Widget page, {double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: MaterialApp(
          home: page,
        ),
      ),
    );
  }

  group('LoginPage & SignUpPage Responsive Tests', () {
    testWidgets('LoginPage renders without overflow on 360x640, 768x1024, landscape', (tester) async {
      for (final size in [const Size(360, 640), const Size(768, 1024), const Size(640, 360)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildTestableWidget(const LoginPage()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('SignUpPage renders without overflow on 360x640, 768x1024, landscape', (tester) async {
      for (final size in [const Size(360, 640), const Size(768, 1024), const Size(640, 360)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildTestableWidget(const SignUpPage()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });
}
