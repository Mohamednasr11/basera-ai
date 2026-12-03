import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/di/injection_container.dart';
import 'package:bassera_ai/features/planYourProject/domain/repositories/project_repository.dart';
import 'package:bassera_ai/features/planYourProject/domain/usecases/create_project_usecase.dart';
import 'package:bassera_ai/features/planYourProject/domain/usecases/patch_project_step_usecase.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/project_setup_cubit.dart';
import 'package:bassera_ai/features/planYourProject/presentation/pages/project_setup_page.dart';

class MockProjectRepository extends Mock implements ProjectRepository {}

void main() {
  late MockProjectRepository mockProjectRepository;

  setUp(() {
    mockProjectRepository = MockProjectRepository();

    if (!sl.isRegistered<PlanYourProjectCubit>()) {
      sl.registerFactory<PlanYourProjectCubit>(() => PlanYourProjectCubit(
        createProjectUseCase: CreateProjectUseCase(mockProjectRepository),
        patchProjectStepUseCase: PatchProjectStepUseCase(mockProjectRepository),
      ));
    }
    if (!sl.isRegistered<ProjectSetupCubit>()) {
      sl.registerFactory<ProjectSetupCubit>(() => ProjectSetupCubit());
    }
  });

  Widget buildTestableWidget({double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PlanYourProjectCubit>(create: (_) => sl<PlanYourProjectCubit>()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MaterialApp(
          home: ProjectSetupPage(),
        ),
      ),
    );
  }

  group('ProjectSetupPage Responsive Tests', () {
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
