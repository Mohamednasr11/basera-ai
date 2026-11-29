import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/data_quality_entity.dart';
import '../repositories/data_quality_repository.dart';

class GetDataQualityUseCase implements UseCase<DataQualityEntity, String> {
  final DataQualityRepository repository;

  GetDataQualityUseCase(this.repository);

  @override
  Future<Either<Failure, DataQualityEntity>> call(String projectId) async {
    return await repository.getProjectDataQuality(projectId);
  }
}
