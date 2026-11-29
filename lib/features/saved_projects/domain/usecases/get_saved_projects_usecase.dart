import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/saved_project_entity.dart';
import '../repositories/saved_projects_repository.dart';

class GetSavedProjectsUseCase implements UseCase<List<SavedProjectEntity>, NoParams> {
  final SavedProjectsRepository repository;

  GetSavedProjectsUseCase(this.repository);

  @override
  Future<Either<Failure, List<SavedProjectEntity>>> call(NoParams params) async {
    return await repository.listProjects();
  }
}
