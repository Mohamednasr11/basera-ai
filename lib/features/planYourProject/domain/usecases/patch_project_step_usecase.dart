import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/project_entity.dart';
import '../repositories/project_repository.dart';

class PatchStepParams {
  final String projectId;
  final int step;
  final Map<String, dynamic> profile;

  PatchStepParams({
    required this.projectId,
    required this.step,
    required this.profile,
  });
}

class PatchProjectStepUseCase implements UseCase<ProjectEntity, PatchStepParams> {
  final ProjectRepository repository;

  PatchProjectStepUseCase(this.repository);

  @override
  Future<Either<Failure, ProjectEntity>> call(PatchStepParams params) async {
    return await repository.patchProjectStep(params.projectId, params.step, params.profile);
  }
}
