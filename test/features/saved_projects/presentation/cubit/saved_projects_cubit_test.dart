import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/usecases/usecase.dart';
import 'package:bassera_ai/features/saved_projects/domain/entities/saved_project_entity.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/delete_project_usecase.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/get_saved_projects_usecase.dart';
import 'package:bassera_ai/features/saved_projects/presentation/cubit/saved_projects_cubit.dart';

class MockGetSavedProjectsUseCase extends Mock implements GetSavedProjectsUseCase {}
class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

void main() {
  group('SavedProjectsCubit', () {
    late SavedProjectsCubit savedProjectsCubit;
    late MockGetSavedProjectsUseCase mockGetSavedProjectsUseCase;
    late MockDeleteProjectUseCase mockDeleteProjectUseCase;

    final testProjects = [
      const SavedProjectEntity(id: '1', projectName: 'P1', status: 'draft', currentStep: 1, updatedAt: '2026-11-29'),
      const SavedProjectEntity(id: '2', projectName: 'P2', status: 'analyzed', currentStep: 5, updatedAt: '2026-11-29'),
    ];

    setUp(() {
      mockGetSavedProjectsUseCase = MockGetSavedProjectsUseCase();
      mockDeleteProjectUseCase = MockDeleteProjectUseCase();
      savedProjectsCubit = SavedProjectsCubit(
        getSavedProjectsUseCase: mockGetSavedProjectsUseCase,
        deleteProjectUseCase: mockDeleteProjectUseCase,
      );
    });

    tearDown(() {
      savedProjectsCubit.close();
    });

    test('initial state has selectedFilterIndex == 0', () {
      expect(savedProjectsCubit.state.selectedFilterIndex, equals(0));
    });

    blocTest<SavedProjectsCubit, SavedProjectsState>(
      'fetchSavedProjects emits Loading and Loaded states',
      build: () {
        when(() => mockGetSavedProjectsUseCase(NoParams()))
            .thenAnswer((_) async => Right(testProjects));
        return savedProjectsCubit;
      },
      act: (cubit) => cubit.fetchSavedProjects(),
      expect: () => [
        const SavedProjectsLoadingState(selectedFilterIndex: 0),
        SavedProjectsLoadedState(testProjects, selectedFilterIndex: 0),
      ],
    );
  });
}
