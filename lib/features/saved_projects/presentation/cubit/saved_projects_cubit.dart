import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/saved_project_entity.dart';
import '../../domain/usecases/delete_project_usecase.dart';
import '../../domain/usecases/get_saved_projects_usecase.dart';

part 'saved_projects_state.dart';

class SavedProjectsCubit extends Cubit<SavedProjectsState> {
  final GetSavedProjectsUseCase getSavedProjectsUseCase;
  final DeleteProjectUseCase deleteProjectUseCase;

  SavedProjectsCubit({
    required this.getSavedProjectsUseCase,
    required this.deleteProjectUseCase,
  }) : super(SavedProjectsInitialState());

  Future<void> fetchSavedProjects() async {
    emit(SavedProjectsLoadingState());
    final result = await getSavedProjectsUseCase(NoParams());
    result.fold(
      (failure) => emit(SavedProjectsErrorState(failure.message)),
      (projects) => emit(SavedProjectsLoadedState(projects)),
    );
  }

  Future<void> removeProject(String projectId) async {
    final result = await deleteProjectUseCase(projectId);
    result.fold(
      (failure) => emit(SavedProjectsErrorState(failure.message)),
      (_) => fetchSavedProjects(),
    );
  }
}
