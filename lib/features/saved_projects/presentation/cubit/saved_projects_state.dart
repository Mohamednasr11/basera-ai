part of 'saved_projects_cubit.dart';

abstract class SavedProjectsState extends Equatable {
  const SavedProjectsState();

  @override
  List<Object?> get props => [];
}

class SavedProjectsInitialState extends SavedProjectsState {}

class SavedProjectsLoadingState extends SavedProjectsState {}

class SavedProjectsLoadedState extends SavedProjectsState {
  final List<SavedProjectEntity> projects;

  const SavedProjectsLoadedState(this.projects);

  @override
  List<Object?> get props => [projects];
}

class SavedProjectsErrorState extends SavedProjectsState {
  final String message;

  const SavedProjectsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
