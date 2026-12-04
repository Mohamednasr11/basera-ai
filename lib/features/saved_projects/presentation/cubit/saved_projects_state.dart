part of 'saved_projects_cubit.dart';

abstract class SavedProjectsState extends Equatable {
  final int selectedFilterIndex;

  const SavedProjectsState({this.selectedFilterIndex = 0});

  @override
  List<Object?> get props => [selectedFilterIndex];
}

class SavedProjectsInitialState extends SavedProjectsState {
  const SavedProjectsInitialState({super.selectedFilterIndex});
}

class SavedProjectsLoadingState extends SavedProjectsState {
  const SavedProjectsLoadingState({super.selectedFilterIndex});
}

class SavedProjectsLoadedState extends SavedProjectsState {
  final List<SavedProjectEntity> projects;

  const SavedProjectsLoadedState(this.projects, {super.selectedFilterIndex});

  List<SavedProjectEntity> get filteredProjects {
    if (selectedFilterIndex == 1) {
      return projects.where((p) => p.status == 'draft').toList();
    } else if (selectedFilterIndex == 2) {
      return projects.where((p) => p.status == 'analyzed').toList();
    }
    return projects;
  }

  @override
  List<Object?> get props => [projects, selectedFilterIndex];
}

class SavedProjectsErrorState extends SavedProjectsState {
  final String message;
  final List<SavedProjectEntity> previousProjects;

  const SavedProjectsErrorState(
    this.message, {
    super.selectedFilterIndex,
    this.previousProjects = const [],
  });

  @override
  List<Object?> get props => [message, selectedFilterIndex, previousProjects];
}
