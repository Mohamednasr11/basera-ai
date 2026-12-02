import 'package:equatable/equatable.dart';

enum ProjectSetupStatus { initial, loading, success, failure }

class ProjectSetupState extends Equatable {
  final int currentStepIndex;
  final String selectedFieldId;
  final List<String> selectedGoalIds;
  final String selectedDataMode;
  final ProjectSetupStatus status;

  const ProjectSetupState({
    this.currentStepIndex = 0,
    this.selectedFieldId = 'gym_equipment',
    this.selectedGoalIds = const ['competitor_analysis', 'market_opportunities'],
    this.selectedDataMode = 'collecting',
    this.status = ProjectSetupStatus.initial,
  });

  ProjectSetupState copyWith({
    int? currentStepIndex,
    String? selectedFieldId,
    List<String>? selectedGoalIds,
    String? selectedDataMode,
    ProjectSetupStatus? status,
  }) {
    return ProjectSetupState(
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      selectedFieldId: selectedFieldId ?? this.selectedFieldId,
      selectedGoalIds: selectedGoalIds ?? this.selectedGoalIds,
      selectedDataMode: selectedDataMode ?? this.selectedDataMode,
      status: status ?? this.status,
    );
  }

  String get buttonText {
    if (currentStepIndex == 0) return 'التالي  ←';
    if (currentStepIndex == 1) return 'ابتدأ مع بصيرة  ←';
    return 'ابدأ خطوة بخطوة  ←';
  }

  @override
  List<Object?> get props => [
        currentStepIndex,
        selectedFieldId,
        selectedGoalIds,
        selectedDataMode,
        status,
      ];
}
