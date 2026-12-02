import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/features/dataQuality/domain/entities/data_quality_entity.dart';
import 'package:bassera_ai/features/dataQuality/domain/usecases/get_data_quality_usecase.dart';
import 'package:bassera_ai/features/dataQuality/presentation/cubit/data_quality_cubit.dart';

class MockGetDataQualityUseCase extends Mock implements GetDataQualityUseCase {}

void main() {
  group('DataQualityCubit', () {
    late DataQualityCubit dataQualityCubit;
    late MockGetDataQualityUseCase mockGetDataQualityUseCase;

    const testQuality = DataQualityEntity(
      score: 88,
      sections: {'product': 100, 'pricing': 100, 'market_research': 50, 'validation': 100},
      suggestions: [],
      numbersUnknown: false,
    );

    setUp(() {
      mockGetDataQualityUseCase = MockGetDataQualityUseCase();
      dataQualityCubit = DataQualityCubit(getDataQualityUseCase: mockGetDataQualityUseCase);
    });

    tearDown(() {
      dataQualityCubit.close();
    });

    test('initial state is DataQualityInitialState', () {
      expect(dataQualityCubit.state, equals(DataQualityInitialState()));
    });

    blocTest<DataQualityCubit, DataQualityState>(
      'fetchProjectDataQuality emits Loading and Loaded states',
      build: () {
        when(() => mockGetDataQualityUseCase('project-1'))
            .thenAnswer((_) async => const Right(testQuality));
        return dataQualityCubit;
      },
      act: (cubit) => cubit.fetchProjectDataQuality('project-1'),
      expect: () => [
        DataQualityLoadingState(),
        const DataQualityLoadedState(testQuality),
      ],
    );
  });
}
