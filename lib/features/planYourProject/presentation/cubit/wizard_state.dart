import 'package:equatable/equatable.dart';

enum WizardStatus { initial, loading, success, failure }

class WizardState extends Equatable {
  final int activeStep;
  final String selectedStage;
  final List<String> selectedAudienceSegments;
  final List<String> selectedPainPoints;
  final String selectedDemandStrength;
  final bool numbersUnknown;
  final String selectedTestedWithCustomers;
  final String selectedOnlineOnly;
  final String selectedConfidence;
  final WizardStatus status;

  const WizardState({
    this.activeStep = 1,
    this.selectedStage = 'in_development',
    this.selectedAudienceSegments = const ['beginners', 'fitness_enthusiasts'],
    this.selectedPainPoints = const ['high_price', 'takes_space'],
    this.selectedDemandStrength = 'strong',
    this.numbersUnknown = false,
    this.selectedTestedWithCustomers = 'not_yet',
    this.selectedOnlineOnly = 'unsure',
    this.selectedConfidence = 'guess',
    this.status = WizardStatus.initial,
  });

  WizardState copyWith({
    int? activeStep,
    String? selectedStage,
    List<String>? selectedAudienceSegments,
    List<String>? selectedPainPoints,
    String? selectedDemandStrength,
    bool? numbersUnknown,
    String? selectedTestedWithCustomers,
    String? selectedOnlineOnly,
    String? selectedConfidence,
    WizardStatus? status,
  }) {
    return WizardState(
      activeStep: activeStep ?? this.activeStep,
      selectedStage: selectedStage ?? this.selectedStage,
      selectedAudienceSegments: selectedAudienceSegments ?? this.selectedAudienceSegments,
      selectedPainPoints: selectedPainPoints ?? this.selectedPainPoints,
      selectedDemandStrength: selectedDemandStrength ?? this.selectedDemandStrength,
      numbersUnknown: numbersUnknown ?? this.numbersUnknown,
      selectedTestedWithCustomers: selectedTestedWithCustomers ?? this.selectedTestedWithCustomers,
      selectedOnlineOnly: selectedOnlineOnly ?? this.selectedOnlineOnly,
      selectedConfidence: selectedConfidence ?? this.selectedConfidence,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        activeStep,
        selectedStage,
        selectedAudienceSegments,
        selectedPainPoints,
        selectedDemandStrength,
        numbersUnknown,
        selectedTestedWithCustomers,
        selectedOnlineOnly,
        selectedConfidence,
        status,
      ];
}
