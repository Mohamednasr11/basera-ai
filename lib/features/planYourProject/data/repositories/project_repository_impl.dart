import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/project_remote_data_source.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectRemoteDataSource remoteDataSource;

  ProjectRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ProjectEntity>> createProject(Map<String, dynamic> body) async {
    try {
      final res = await remoteDataSource.createProject(body);
      return Right(res);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, ProjectEntity>> patchProjectStep(String projectId, int step, Map<String, dynamic> profile) async {
    try {
      final res = await remoteDataSource.patchProjectStep(projectId, step, profile);
      return Right(res);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, ProjectEntity>> getProject(String projectId) async {
    try {
      final res = await remoteDataSource.getProject(projectId);
      return Right(res);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }
}
