import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/di/injection_container.dart';
import 'package:bassera_ai/features/analysis/domain/repositories/analysis_repository.dart';
import 'package:bassera_ai/features/analysis/domain/usecases/analyze_project_usecase.dart';
import 'package:bassera_ai/features/analysis/domain/usecases/get_report_usecase.dart';
import 'package:bassera_ai/features/analysis/presentation/cubit/analysis_cubit.dart';
import 'package:bassera_ai/features/dataQuality/domain/entities/data_quality_entity.dart';
import 'package:bassera_ai/features/dataQuality/domain/repositories/data_quality_repository.dart';
import 'package:bassera_ai/features/dataQuality/domain/usecases/get_data_quality_usecase.dart';
import 'package:bassera_ai/features/dataQuality/presentation/cubit/data_quality_cubit.dart';
import 'package:bassera_ai/features/dataQuality/presentation/pages/data_quality_page.dart';
import 'package:bassera_ai/features/planYourProject/domain/repositories/project_repository.dart';
import 'package:bassera_ai/features/planYourProject/domain/usecases/create_project_usecase.dart';
import 'package:bassera_ai/features/planYourProject/domain/usecases/patch_project_step_usecase.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/plan_your_project_cubit.dart';

class MockDataQualityRepository extends Mock implements DataQualityRepository {}
class MockAnalysisRepository extends Mock implements AnalysisRepository {}
class MockProjectRepository extends Mock implements ProjectRepository {}

void main() {
  late MockDataQualityRepository mockDataQualityRepository;
  late MockAnalysisRepository mockAnalysisRepository;
  late MockProjectRepository mockProjectRepository;

  const testQuality = DataQualityEntity(
    score: 88,
    sections: {'product': 100, 'pricing': 100, 'market_research': 50, 'validation': 100},
    suggestions: [],
    numbersUnknown: false,
  );

  setUp(() {
    mockDataQualityRepository = MockDataQualityRepository();
    mockAnalysisRepository = MockAnalysisRepository();
    mockProjectRepository = MockProjectRepository();

    when(() => mockDataQualityRepository.getProjectDataQuality('p-1'))
        .thenAnswer((_) async => const Right(testQuality));

    if (!sl.isRegistered<DataQualityCubit>()) {
      sl.registerFactory<DataQualityCubit>(() => DataQualityCubit(
        getDataQualityUseCase: GetDataQualityUseCase(mockDataQualityRepository),
      ));
    }
    if (!sl.isRegistered<AnalysisCubit>()) {
      sl.registerFactory<AnalysisCubit>(() => AnalysisCubit(
        analyzeProjectUseCase: AnalyzeProjectUseCase(mockAnalysisRepository),
        getReportUseCase: GetReportUseCase(mockAnalysisRepository),
      ));
    }
    if (!sl.isRegistered<PlanYourProjectCubit>()) {
      final cubit = PlanYourProjectCubit(
        createProjectUseCase: CreateProjectUseCase(mockProjectRepository),
        patchProjectStepUseCase: PatchProjectStepUseCase(mockProjectRepository),
      );
      cubit.currentProjectId = 'p-1';
      sl.registerFactory<PlanYourProjectCubit>(() => cubit);
    }
  });

  Widget buildTestableWidget({double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PlanYourProjectCubit>(create: (_) => sl<PlanYourProjectCubit>()),
        BlocProvider<DataQualityCubit>(create: (_) => sl<DataQualityCubit>()),
        BlocProvider<AnalysisCubit>(create: (_) => sl<AnalysisCubit>()),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MaterialApp(
          home: DataQualityPage(),
        ),
      ),
    );
  }

  group('DataQualityPage Responsive Tests', () {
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
