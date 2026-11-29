import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/field_catalog_entity.dart';

abstract class MetaRepository {
  Future<Either<Failure, FieldCatalogEntity>> getMeta();
}
