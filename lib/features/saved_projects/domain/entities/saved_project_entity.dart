import 'package:equatable/equatable.dart';

class SavedProjectEntity extends Equatable {
  final String id;
  final String status;
  final int currentStep;
  final String projectName;
  final String updatedAt;

  const SavedProjectEntity({
    required this.id,
    required this.status,
    required this.currentStep,
    required this.projectName,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, status, currentStep, projectName, updatedAt];
}
