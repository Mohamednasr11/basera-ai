import '../../../../core/network/api_client.dart';
import '../models/data_quality_model.dart';

abstract class DataQualityRemoteDataSource {
  Future<DataQualityModel> getProjectDataQuality(String projectId);
}

class DataQualityRemoteDataSourceImpl implements DataQualityRemoteDataSource {
  final ApiClient apiClient;

  DataQualityRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<DataQualityModel> getProjectDataQuality(String projectId) async {
    final res = await apiClient.getProjectDataQuality(projectId);
    return DataQualityModel.fromJson(res);
  }
}
