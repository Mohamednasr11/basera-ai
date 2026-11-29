import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/analysis_report_entity.dart';

abstract class AnalysisRepository {
  Future<Either<Failure, AnalysisReportEntity>> analyzeProject(String projectId);
  Future<Either<Failure, AnalysisReportEntity>> getProjectReport(String projectId, {String lang = 'ar'});
}
