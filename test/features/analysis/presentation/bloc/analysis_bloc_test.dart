import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/error/failures.dart';
import 'package:bassera_ai/features/analysis/domain/entities/analysis_report_entity.dart';
import 'package:bassera_ai/features/analysis/domain/repositories/prediction_repository.dart';
import 'package:bassera_ai/features/analysis/presentation/bloc/analysis_bloc.dart';
import 'package:bassera_ai/features/analysis/presentation/bloc/analysis_event.dart';
import 'package:bassera_ai/features/analysis/presentation/bloc/analysis_state.dart';

class MockPredictionRepository extends Mock implements PredictionRepository {}

void main() {
  group('AnalysisBloc', () {
    late AnalysisBloc analysisBloc;
    late MockPredictionRepository mockPredictionRepository;

    const testReport = AnalysisReportEntity(
      analysisId: 'a-1',
      generatedAt: '2026-11-29',
      modelVersion: '1.0',
      prediction: {'prediction': 'Likely to Succeed'},
      verdict: VerdictEntity(status: 'Pass', blockers: [], nextActions: []),
    );

    setUp(() {
      mockPredictionRepository = MockPredictionRepository();
      analysisBloc = AnalysisBloc(predictionRepository: mockPredictionRepository);
    });

    tearDown(() {
      analysisBloc.close();
    });

    test('initial state has AnalysisStatus.initial', () {
      expect(analysisBloc.state, equals(const AnalysisState()));
    });

    blocTest<AnalysisBloc, AnalysisState>(
      'emits loading and success states on AnalysisStarted',
      build: () {
        when(() => mockPredictionRepository.analyzeProject('p-1', cancelToken: any(named: 'cancelToken')))
            .thenAnswer((_) async => const Right(testReport));
        return analysisBloc;
      },
      act: (bloc) => bloc.add(const AnalysisStarted('p-1')),
      expect: () => [
        const AnalysisState(status: AnalysisStatus.loading),
        const AnalysisState(status: AnalysisStatus.success, report: testReport),
      ],
    );

    blocTest<AnalysisBloc, AnalysisState>(
      'emits failure state on ServerFailure',
      build: () {
        when(() => mockPredictionRepository.analyzeProject('p-err', cancelToken: any(named: 'cancelToken')))
            .thenAnswer((_) async => const Left(ServerFailure('حدث خطأ في الخادم')));
        return analysisBloc;
      },
      act: (bloc) => bloc.add(const AnalysisStarted('p-err')),
      expect: () => [
        const AnalysisState(status: AnalysisStatus.loading),
        const AnalysisState(status: AnalysisStatus.failure, errorMessage: 'حدث خطأ في الخادم'),
      ],
    );
  });
}
