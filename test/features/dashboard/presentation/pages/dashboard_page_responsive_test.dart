import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/di/injection_container.dart';
import 'package:bassera_ai/core/usecases/usecase.dart';
import 'package:bassera_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:bassera_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:bassera_ai/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:bassera_ai/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:bassera_ai/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:bassera_ai/features/saved_projects/domain/entities/saved_project_entity.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/delete_project_usecase.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/get_saved_projects_usecase.dart';
import 'package:bassera_ai/features/saved_projects/presentation/cubit/saved_projects_cubit.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockGetSavedProjectsUseCase extends Mock implements GetSavedProjectsUseCase {}
class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockGetSavedProjectsUseCase mockGetSavedProjectsUseCase;
  late MockDeleteProjectUseCase mockDeleteProjectUseCase;

  const testUser = UserEntity(uid: 'u-1', email: 'test@example.com', displayName: 'User Test');

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockGetSavedProjectsUseCase = MockGetSavedProjectsUseCase();
    mockDeleteProjectUseCase = MockDeleteProjectUseCase();

    when(() => mockAuthRepository.authStateChanges)
        .thenAnswer((_) => Stream<UserEntity?>.value(testUser));
    when(() => mockGetSavedProjectsUseCase(NoParams()))
        .thenAnswer((_) async => const Right(<SavedProjectEntity>[]));

    if (!sl.isRegistered<AuthCubit>()) {
      sl.registerFactory<AuthCubit>(() => AuthCubit(authRepository: mockAuthRepository));
    }
    if (!sl.isRegistered<DashboardCubit>()) {
      sl.registerFactory<DashboardCubit>(() => DashboardCubit());
    }
    if (!sl.isRegistered<SavedProjectsCubit>()) {
      sl.registerFactory<SavedProjectsCubit>(() => SavedProjectsCubit(
        getSavedProjectsUseCase: mockGetSavedProjectsUseCase,
        deleteProjectUseCase: mockDeleteProjectUseCase,
      ));
    }
  });

  Widget buildTestableWidget({double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()),
        BlocProvider<SavedProjectsCubit>(create: (_) => sl<SavedProjectsCubit>()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MaterialApp(
          home: DashboardPage(),
        ),
      ),
    );
  }

  group('DashboardPage Responsive Tests', () {
    testWidgets('DashboardPage renders without overflow on 360x640, 768x1024, landscape', (tester) async {
      for (final size in [const Size(360, 640), const Size(768, 1024), const Size(640, 360)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildTestableWidget());
        await tester.pump();

        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('DashboardPage renders without overflow with text scale 1.5', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestableWidget(textScale: 1.5));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
