import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/field_catalog_entity.dart';
import '../../domain/repositories/meta_repository.dart';
import '../datasources/meta_remote_data_source.dart';

class MetaRepositoryImpl implements MetaRepository {
  final MetaRemoteDataSource remoteDataSource;

  MetaRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, FieldCatalogEntity>> getMeta() async {
    try {
      final res = await remoteDataSource.getMeta();
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
