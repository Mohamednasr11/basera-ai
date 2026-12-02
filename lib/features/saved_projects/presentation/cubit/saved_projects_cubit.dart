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
  }) : super(const SavedProjectsInitialState());

  void setFilterIndex(int filterIndex) {
    if (state.selectedFilterIndex == filterIndex || isClosed) return;
    final currentFilter = filterIndex;
    if (state is SavedProjectsLoadedState) {
      final currentState = state as SavedProjectsLoadedState;
      emit(SavedProjectsLoadedState(currentState.projects, selectedFilterIndex: currentFilter));
    } else if (state is SavedProjectsLoadingState) {
      emit(SavedProjectsLoadingState(selectedFilterIndex: currentFilter));
    } else if (state is SavedProjectsErrorState) {
      final currentState = state as SavedProjectsErrorState;
      emit(SavedProjectsErrorState(currentState.message, selectedFilterIndex: currentFilter));
    }
  }

  Future<void> fetchSavedProjects() async {
    final currentFilter = state.selectedFilterIndex;
    emit(SavedProjectsLoadingState(selectedFilterIndex: currentFilter));
    final result = await getSavedProjectsUseCase(NoParams());
    if (isClosed) return;
    result.fold(
      (failure) => emit(SavedProjectsErrorState(failure.message, selectedFilterIndex: currentFilter)),
      (projects) => emit(SavedProjectsLoadedState(projects, selectedFilterIndex: currentFilter)),
    );
  }

  Future<void> removeProject(String projectId) async {
    final currentFilter = state.selectedFilterIndex;
    final result = await deleteProjectUseCase(projectId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(SavedProjectsErrorState(failure.message, selectedFilterIndex: currentFilter)),
      (_) => fetchSavedProjects(),
    );
  }
}
