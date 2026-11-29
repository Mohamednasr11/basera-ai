import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/project_entity.dart';
import '../repositories/project_repository.dart';

class CreateProjectUseCase implements UseCase<ProjectEntity, Map<String, dynamic>> {
  final ProjectRepository repository;

  CreateProjectUseCase(this.repository);

  @override
  Future<Either<Failure, ProjectEntity>> call(Map<String, dynamic> params) async {
    return await repository.createProject(params);
  }
}
