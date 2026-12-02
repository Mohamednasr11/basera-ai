import '../../../../core/network/api_client.dart';
import '../models/saved_project_model.dart';

abstract class SavedProjectsRemoteDataSource {
  Future<List<SavedProjectModel>> listProjects();
  Future<void> deleteProject(String projectId);
}

class SavedProjectsRemoteDataSourceImpl implements SavedProjectsRemoteDataSource {
  final ApiClient apiClient;

  SavedProjectsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<SavedProjectModel>> listProjects() async {
    final res = await apiClient.listProjects();
    final list = (res['data'] as List<dynamic>?) ?? [];
    return list.map((e) => SavedProjectModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> deleteProject(String projectId) async {
    await apiClient.deleteProject(projectId);
  }
}
