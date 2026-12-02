import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/data_quality_entity.dart';
import '../../domain/repositories/data_quality_repository.dart';
import '../datasources/data_quality_remote_data_source.dart';

class DataQualityRepositoryImpl implements DataQualityRepository {
  final DataQualityRemoteDataSource remoteDataSource;

  DataQualityRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, DataQualityEntity>> getProjectDataQuality(String projectId) async {
    try {
      final res = await remoteDataSource.getProjectDataQuality(projectId);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
