import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/saved_project_entity.dart';

abstract class SavedProjectsRepository {
  Future<Either<Failure, List<SavedProjectEntity>>> listProjects();
  Future<Either<Failure, void>> deleteProject(String projectId);
}
