import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/project_entity.dart';

abstract class ProjectRepository {
  Future<Either<Failure, ProjectEntity>> createProject(Map<String, dynamic> body);
  Future<Either<Failure, ProjectEntity>> patchProjectStep(String projectId, int step, Map<String, dynamic> profile);
  Future<Either<Failure, ProjectEntity>> getProject(String projectId);
}
