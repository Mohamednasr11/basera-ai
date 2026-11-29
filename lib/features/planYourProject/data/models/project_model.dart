import '../../domain/entities/project_entity.dart';

class ProjectModel extends ProjectEntity {
  const ProjectModel({
    required super.id,
    required super.status,
    required super.currentStep,
    required super.profile,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    return ProjectModel(
      id: data['id'] ?? '',
      status: data['status'] ?? 'draft',
      currentStep: data['current_step'] ?? 0,
      profile: (data['profile'] as Map<String, dynamic>?) ?? {},
    );
  }
}
