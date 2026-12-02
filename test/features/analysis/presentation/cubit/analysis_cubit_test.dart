import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/features/analysis/domain/entities/analysis_report_entity.dart';
import 'package:bassera_ai/features/analysis/domain/usecases/analyze_project_usecase.dart';
import 'package:bassera_ai/features/analysis/domain/usecases/get_report_usecase.dart';
import 'package:bassera_ai/features/analysis/presentation/cubit/analysis_cubit.dart';

class MockAnalyzeProjectUseCase extends Mock implements AnalyzeProjectUseCase {}
class MockGetReportUseCase extends Mock implements GetReportUseCase {}

void main() {
  group('AnalysisCubit', () {
    late AnalysisCubit analysisCubit;
    late MockAnalyzeProjectUseCase mockAnalyzeProjectUseCase;
    late MockGetReportUseCase mockGetReportUseCase;

    const testReport = AnalysisReportEntity(
      analysisId: 'a-1',
      generatedAt: '2026-11-29',
      modelVersion: '1.0',
      prediction: {'prediction': 'Likely to Succeed'},
      verdict: VerdictEntity(
        status: 'Pass',
        blockers: [],
        nextActions: [],
      ),
    );

    setUp(() {
      mockAnalyzeProjectUseCase = MockAnalyzeProjectUseCase();
      mockGetReportUseCase = MockGetReportUseCase();
      analysisCubit = AnalysisCubit(
        analyzeProjectUseCase: mockAnalyzeProjectUseCase,
        getReportUseCase: mockGetReportUseCase,
      );
    });

    tearDown(() {
      analysisCubit.close();
    });

    test('initial state is AnalysisInitialState', () {
      expect(analysisCubit.state, equals(AnalysisInitialState()));
    });

    blocTest<AnalysisCubit, AnalysisState>(
      'runAnalysis emits Loading and Loaded states',
      build: () {
        when(() => mockAnalyzeProjectUseCase('p-1'))
            .thenAnswer((_) async => const Right(testReport));
        return analysisCubit;
      },
      act: (cubit) => cubit.runAnalysis('p-1'),
      expect: () => [
        AnalysisLoadingState(),
        const AnalysisLoadedState(testReport),
      ],
    );
  });
}
