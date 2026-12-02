import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/field_catalog_entity.dart';
import '../repositories/meta_repository.dart';

class GetMetaUseCase implements UseCase<FieldCatalogEntity, NoParams> {
  final MetaRepository repository;

  GetMetaUseCase(this.repository);

  @override
  Future<Either<Failure, FieldCatalogEntity>> call(NoParams params) async {
    return await repository.getMeta();
  }
}
