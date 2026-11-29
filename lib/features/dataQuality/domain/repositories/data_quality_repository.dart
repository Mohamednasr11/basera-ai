import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/data_quality_entity.dart';

abstract class DataQualityRepository {
  Future<Either<Failure, DataQualityEntity>> getProjectDataQuality(String projectId);
}
