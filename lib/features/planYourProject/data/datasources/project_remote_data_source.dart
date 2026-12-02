import '../../../../core/network/api_client.dart';
import '../models/project_model.dart';

abstract class ProjectRemoteDataSource {
  Future<ProjectModel> createProject(Map<String, dynamic> body);
  Future<ProjectModel> patchProjectStep(String projectId, int step, Map<String, dynamic> profile);
  Future<ProjectModel> getProject(String projectId);
}

class ProjectRemoteDataSourceImpl implements ProjectRemoteDataSource {
  final ApiClient apiClient;

  ProjectRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ProjectModel> createProject(Map<String, dynamic> body) async {
    final res = await apiClient.createProject(body);
    return ProjectModel.fromJson(res);
  }

  @override
  Future<ProjectModel> patchProjectStep(String projectId, int step, Map<String, dynamic> profile) async {
    final body = {
      'step': step,
      'profile': profile,
    };
    final res = await apiClient.patchProject(projectId, body);
    return ProjectModel.fromJson(res);
  }

  @override
  Future<ProjectModel> getProject(String projectId) async {
    final res = await apiClient.getProject(projectId);
    return ProjectModel.fromJson(res);
  }
}
