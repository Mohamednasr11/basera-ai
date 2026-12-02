import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/analysis_report_entity.dart';
import '../repositories/analysis_repository.dart';

class AnalyzeProjectUseCase implements UseCase<AnalysisReportEntity, String> {
  final AnalysisRepository repository;

  AnalyzeProjectUseCase(this.repository);

  @override
  Future<Either<Failure, AnalysisReportEntity>> call(String projectId) async {
    return await repository.analyzeProject(projectId);
  }
}
