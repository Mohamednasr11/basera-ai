import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/di/injection_container.dart';
import 'package:bassera_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:bassera_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:bassera_ai/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bassera_ai/features/profile/presentation/pages/profile_page.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  const testUser = UserEntity(uid: 'u-1', email: 'test@example.com', displayName: 'Profile User');

  setUp(() {
    mockAuthRepository = MockAuthRepository();

    when(() => mockAuthRepository.authStateChanges)
        .thenAnswer((_) => Stream<UserEntity?>.value(testUser));

    if (!sl.isRegistered<AuthCubit>()) {
      sl.registerFactory<AuthCubit>(() => AuthCubit(authRepository: mockAuthRepository));
    }
    if (!sl.isRegistered<ProfileCubit>()) {
      sl.registerFactory<ProfileCubit>(() => ProfileCubit());
    }
  });

  Widget buildTestableWidget({double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MaterialApp(
          home: ProfilePage(),
        ),
      ),
    );
  }

  group('ProfilePage Responsive Tests', () {
    testWidgets('renders without overflow on 360x640, 768x1024, landscape', (tester) async {
      for (final size in [const Size(360, 640), const Size(768, 1024), const Size(640, 360)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildTestableWidget());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('renders without overflow with text scale 1.5', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestableWidget(textScale: 1.5));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
