import '../constants/api_constants.dart';
import 'dio_client.dart';

class ApiClient {
  final DioClient _dioClient;

  ApiClient({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  Map<String, dynamic> _sanitizeGoalPayload(Map<String, dynamic> body) {
    final sanitized = Map<String, dynamic>.from(body);
    if (sanitized.containsKey('goal_amount') && sanitized.containsKey('usd_goal')) {
      sanitized.remove('usd_goal');
    }
    return sanitized;
  }

  // Legacy Endpoints
  Future<Map<String, dynamic>> postInsights(Map<String, dynamic> body) async {
    final sanitized = _sanitizeGoalPayload(body);
    final response = await _dioClient.post(ApiConstants.insights, data: sanitized);
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> postReadiness(Map<String, dynamic> body) async {
    final sanitized = _sanitizeGoalPayload(body);
    final response = await _dioClient.post(ApiConstants.readiness, data: sanitized);
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> postPredict(Map<String, dynamic> body) async {
    final sanitized = _sanitizeGoalPayload(body);
    final response = await _dioClient.post(ApiConstants.predict, data: sanitized);
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  // Meta Catalog Endpoint
  Future<Map<String, dynamic>> getMeta() async {
    final response = await _dioClient.get(ApiConstants.meta);
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  // Projects CRUD Endpoints (Firebase Authenticated User UID injected by ApiInterceptor)
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> body) async {
    final response = await _dioClient.post(
      ApiConstants.projects,
      data: body,
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> patchProject(String projectId, Map<String, dynamic> body) async {
    final response = await _dioClient.patch(
      '${ApiConstants.projects}/$projectId',
      data: body,
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> getProject(String projectId) async {
    final response = await _dioClient.get(
      '${ApiConstants.projects}/$projectId',
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> listProjects() async {
    final response = await _dioClient.get(
      ApiConstants.projects,
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<void> deleteProject(String projectId) async {
    await _dioClient.delete(
      '${ApiConstants.projects}/$projectId',
    );
  }

  // Data Quality Endpoint
  Future<Map<String, dynamic>> getProjectDataQuality(String projectId) async {
    final response = await _dioClient.post(
      '${ApiConstants.projects}/$projectId/data-quality',
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  // Analysis & Report Endpoints
  Future<Map<String, dynamic>> analyzeProject(String projectId) async {
    final response = await _dioClient.post(
      '${ApiConstants.projects}/$projectId/analyze',
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> getProjectReport(String projectId, {String lang = 'ar'}) async {
    final response = await _dioClient.get(
      '${ApiConstants.projects}/$projectId/report?lang=$lang',
    );
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<List<int>> downloadProjectReportPdf(String projectId, {String lang = 'ar'}) async {
    final response = await _dioClient.get(
      '${ApiConstants.projects}/$projectId/report.pdf?lang=$lang',
    );
    if (response.data is List<int>) {
      return response.data as List<int>;
    }
    return [];
  }
}
