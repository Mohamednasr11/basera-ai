part of 'plan_your_project_cubit.dart';

abstract class PlanYourProjectState extends Equatable {
  const PlanYourProjectState();

  @override
  List<Object?> get props => [];
}

class PlanYourProjectInitialState extends PlanYourProjectState {}

class PlanYourProjectLoadingState extends PlanYourProjectState {}

class PlanYourProjectStepState extends PlanYourProjectState {
  final int currentStep;
  final ProjectEntity project;

  const PlanYourProjectStepState({
    required this.currentStep,
    required this.project,
  });

  @override
  List<Object?> get props => [currentStep, project];
}

class PlanYourProjectErrorState extends PlanYourProjectState {
  final String message;

  const PlanYourProjectErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
