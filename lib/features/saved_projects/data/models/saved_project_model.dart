import '../../domain/entities/saved_project_entity.dart';

class SavedProjectModel extends SavedProjectEntity {
  const SavedProjectModel({
    required super.id,
    required super.status,
    required super.currentStep,
    required super.projectName,
    required super.updatedAt,
    super.fieldId,
  });

  factory SavedProjectModel.fromJson(Map<String, dynamic> json) {
    return SavedProjectModel(
      id: json['id'] ?? '',
      status: json['status'] ?? 'draft',
      currentStep: json['current_step'] ?? 0,
      projectName: json['project_name'] ?? 'مشروع بدون اسم',
      updatedAt: json['updated_at'] ?? '',
      fieldId: json['field_id'],
    );
  }
}
