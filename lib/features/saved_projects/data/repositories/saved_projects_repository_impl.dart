import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/saved_project_entity.dart';
import '../../domain/repositories/saved_projects_repository.dart';
import '../datasources/saved_projects_remote_data_source.dart';

class SavedProjectsRepositoryImpl implements SavedProjectsRepository {
  final SavedProjectsRemoteDataSource remoteDataSource;

  SavedProjectsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<SavedProjectEntity>>> listProjects() async {
    try {
      final res = await remoteDataSource.listProjects();
      return Right(res);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProject(String projectId) async {
    try {
      await remoteDataSource.deleteProject(projectId);
      return const Right(null);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }
}
