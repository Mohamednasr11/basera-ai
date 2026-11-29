import '../constants/api_constants.dart';
import 'dio_client.dart';

class ApiClient {
  final DioClient _dioClient;

  ApiClient({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  Future<Map<String, dynamic>> postInsights(Map<String, dynamic> body) async {
    final response = await _dioClient.post(ApiConstants.insights, data: body);
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> postReadiness(Map<String, dynamic> body) async {
    final response = await _dioClient.post(ApiConstants.readiness, data: body);
    return response.data is Map<String, dynamic> ? response.data : {};
  }

  Future<Map<String, dynamic>> postPredict(Map<String, dynamic> body) async {
    final response = await _dioClient.post(ApiConstants.predict, data: body);
    return response.data is Map<String, dynamic> ? response.data : {};
  }
}
