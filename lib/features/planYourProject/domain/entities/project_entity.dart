import 'package:equatable/equatable.dart';

class ProjectEntity extends Equatable {
  final String id;
  final String status;
  final int currentStep;
  final Map<String, dynamic> profile;

  const ProjectEntity({
    required this.id,
    required this.status,
    required this.currentStep,
    required this.profile,
  });

  @override
  List<Object?> get props => [id, status, currentStep, profile];
}
