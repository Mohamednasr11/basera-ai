import '../../../../core/network/api_client.dart';
import '../models/analysis_report_model.dart';

abstract class AnalysisRemoteDataSource {
  Future<AnalysisReportModel> analyzeProject(String projectId);
  Future<AnalysisReportModel> getProjectReport(String projectId, {String lang = 'ar'});
  Future<List<int>> downloadReportPdf(String projectId, {String lang = 'ar'});
}

class AnalysisRemoteDataSourceImpl implements AnalysisRemoteDataSource {
  final ApiClient apiClient;

  AnalysisRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AnalysisReportModel> analyzeProject(String projectId) async {
    final res = await apiClient.analyzeProject(projectId);
    return AnalysisReportModel.fromJson(res);
  }

  @override
  Future<AnalysisReportModel> getProjectReport(String projectId, {String lang = 'ar'}) async {
    final res = await apiClient.getProjectReport(projectId, lang: lang);
    return AnalysisReportModel.fromJson(res);
  }

  @override
  Future<List<int>> downloadReportPdf(String projectId, {String lang = 'ar'}) async {
    return await apiClient.downloadProjectReportPdf(projectId, lang: lang);
  }
}
