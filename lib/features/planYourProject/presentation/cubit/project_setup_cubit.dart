import 'package:flutter_bloc/flutter_bloc.dart';
import 'project_setup_state.dart';

class ProjectSetupCubit extends Cubit<ProjectSetupState> {
  ProjectSetupCubit() : super(const ProjectSetupState());

  void selectField(String fieldId) {
    if (state.selectedFieldId != fieldId && !isClosed) {
      emit(state.copyWith(selectedFieldId: fieldId));
    }
  }

  void toggleGoal(String goalId) {
    if (isClosed) return;
    final currentGoals = List<String>.from(state.selectedGoalIds);
    if (currentGoals.contains(goalId)) {
      if (currentGoals.length > 1) {
        currentGoals.remove(goalId);
      }
    } else {
      currentGoals.add(goalId);
    }
    emit(state.copyWith(selectedGoalIds: currentGoals));
  }

  void selectDataMode(String mode) {
    if (state.selectedDataMode != mode && !isClosed) {
      emit(state.copyWith(selectedDataMode: mode));
    }
  }

  void setStepIndex(int index) {
    if (state.currentStepIndex != index && !isClosed) {
      emit(state.copyWith(currentStepIndex: index));
    }
  }
}
