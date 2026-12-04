import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/di/injection_container.dart';
import 'package:bassera_ai/core/usecases/usecase.dart';
import 'package:bassera_ai/features/planYourProject/domain/repositories/project_repository.dart';
import 'package:bassera_ai/features/planYourProject/domain/usecases/create_project_usecase.dart';
import 'package:bassera_ai/features/planYourProject/domain/usecases/patch_project_step_usecase.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import 'package:bassera_ai/features/saved_projects/domain/entities/saved_project_entity.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/delete_project_usecase.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/get_saved_projects_usecase.dart';
import 'package:bassera_ai/features/saved_projects/presentation/cubit/saved_projects_cubit.dart';
import 'package:bassera_ai/features/saved_projects/presentation/pages/saved_projects_page.dart';

class MockGetSavedProjectsUseCase extends Mock implements GetSavedProjectsUseCase {}
class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}
class MockProjectRepository extends Mock implements ProjectRepository {}

void main() {
  late MockGetSavedProjectsUseCase mockGetSavedProjectsUseCase;
  late MockDeleteProjectUseCase mockDeleteProjectUseCase;
  late MockProjectRepository mockProjectRepository;

  setUp(() {
    mockGetSavedProjectsUseCase = MockGetSavedProjectsUseCase();
    mockDeleteProjectUseCase = MockDeleteProjectUseCase();
    mockProjectRepository = MockProjectRepository();

    when(() => mockGetSavedProjectsUseCase(NoParams()))
        .thenAnswer((_) async => const Right(<SavedProjectEntity>[]));

    if (!sl.isRegistered<SavedProjectsCubit>()) {
      sl.registerFactory<SavedProjectsCubit>(() => SavedProjectsCubit(
        getSavedProjectsUseCase: mockGetSavedProjectsUseCase,
        deleteProjectUseCase: mockDeleteProjectUseCase,
      ));
    }
    if (!sl.isRegistered<PlanYourProjectCubit>()) {
      sl.registerFactory<PlanYourProjectCubit>(() => PlanYourProjectCubit(
        createProjectUseCase: CreateProjectUseCase(mockProjectRepository),
        patchProjectStepUseCase: PatchProjectStepUseCase(mockProjectRepository),
      ));
    }
  });

  Widget buildTestableWidget({double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SavedProjectsCubit>(create: (_) => sl<SavedProjectsCubit>()),
        BlocProvider<PlanYourProjectCubit>(create: (_) => sl<PlanYourProjectCubit>()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MaterialApp(
          home: SavedProjectsPage(),
        ),
      ),
    );
  }

  group('SavedProjectsPage Responsive Tests', () {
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
