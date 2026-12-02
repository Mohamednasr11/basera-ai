import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../entities/analysis_report_entity.dart';

abstract class PredictionRepository {
  Future<Either<Failure, AnalysisReportEntity>> analyzeProject(
    String projectId, {
    CancelToken? cancelToken,
  });

  Future<Either<Failure, AnalysisReportEntity>> getProjectReport(
    String projectId, {
    String lang = 'ar',
    CancelToken? cancelToken,
  });
}
