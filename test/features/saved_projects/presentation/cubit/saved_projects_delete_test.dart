import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bassera_ai/core/error/failures.dart';
import 'package:bassera_ai/core/usecases/usecase.dart';
import 'package:bassera_ai/features/saved_projects/domain/entities/saved_project_entity.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/delete_project_usecase.dart';
import 'package:bassera_ai/features/saved_projects/domain/usecases/get_saved_projects_usecase.dart';
import 'package:bassera_ai/features/saved_projects/presentation/cubit/saved_projects_cubit.dart';

class MockGetSavedProjectsUseCase extends Mock implements GetSavedProjectsUseCase {}
class MockDeleteProjectUseCase extends Mock implements DeleteProjectUseCase {}

void main() {
  group('SavedProjectsCubit Delete & Rollback Tests', () {
    late SavedProjectsCubit savedProjectsCubit;
    late MockGetSavedProjectsUseCase mockGetSavedProjectsUseCase;
    late MockDeleteProjectUseCase mockDeleteProjectUseCase;

    const testProject1 = SavedProjectEntity(id: 'p-1', projectName: 'Project One', status: 'draft', currentStep: 1, updatedAt: '2026-12-01');
    const testProject2 = SavedProjectEntity(id: 'p-2', projectName: 'Project Two', status: 'analyzed', currentStep: 5, updatedAt: '2026-12-01');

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

    blocTest<SavedProjectsCubit, SavedProjectsState>(
      'removes project optimistically when delete succeeds',
      build: () {
        when(() => mockDeleteProjectUseCase('p-1'))
            .thenAnswer((_) async => const Right(null));
        when(() => mockGetSavedProjectsUseCase(NoParams()))
            .thenAnswer((_) async => const Right([testProject2]));
        return savedProjectsCubit;
      },
      seed: () => const SavedProjectsLoadedState([testProject1, testProject2]),
      act: (cubit) => cubit.removeProject('p-1'),
      expect: () => [
        const SavedProjectsLoadedState([testProject2]),
        const SavedProjectsLoadingState(),
        const SavedProjectsLoadedState([testProject2]),
      ],
    );

    blocTest<SavedProjectsCubit, SavedProjectsState>(
      'rolls back and emits ErrorState when delete fails, keeping list intact',
      build: () {
        when(() => mockDeleteProjectUseCase('p-1'))
            .thenAnswer((_) async => const Left(ServerFailure('Project not found')));
        return savedProjectsCubit;
      },
      seed: () => const SavedProjectsLoadedState([testProject1, testProject2]),
      act: (cubit) => cubit.removeProject('p-1'),
      expect: () => [
        const SavedProjectsLoadedState([testProject2]),
        const SavedProjectsLoadedState([testProject1, testProject2]),
        const SavedProjectsErrorState('Project not found', previousProjects: [testProject1, testProject2]),
        const SavedProjectsLoadedState([testProject1, testProject2]),
      ],
    );
  });
}
