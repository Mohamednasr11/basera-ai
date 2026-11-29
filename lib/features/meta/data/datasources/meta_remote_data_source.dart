import '../../../../core/network/api_client.dart';
import '../models/field_catalog_model.dart';

abstract class MetaRemoteDataSource {
  Future<FieldCatalogModel> getMeta();
}

class MetaRemoteDataSourceImpl implements MetaRemoteDataSource {
  final ApiClient apiClient;

  MetaRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<FieldCatalogModel> getMeta() async {
    final res = await apiClient.getMeta();
    return FieldCatalogModel.fromJson(res);
  }
}
