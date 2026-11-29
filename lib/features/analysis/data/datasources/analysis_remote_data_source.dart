import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/analysis_response_model.dart';

abstract class AnalysisRemoteDataSource {
  Future<AnalysisResponseModel> analyzeCampaign(Map<String, dynamic> body);
}

class AnalysisRemoteDataSourceImpl implements AnalysisRemoteDataSource {
  final DioClient client;

  AnalysisRemoteDataSourceImpl({required this.client});

  @override
  Future<AnalysisResponseModel> analyzeCampaign(Map<String, dynamic> body) async {
    final response = await client.post(ApiConstants.insights, data: body);
    return AnalysisResponseModel.fromJson(response.data);
  }
}
