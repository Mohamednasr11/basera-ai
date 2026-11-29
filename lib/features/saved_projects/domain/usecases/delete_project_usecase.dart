import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/saved_projects_repository.dart';

class DeleteProjectUseCase implements UseCase<void, String> {
  final SavedProjectsRepository repository;

  DeleteProjectUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String projectId) async {
    return await repository.deleteProject(projectId);
  }
}
