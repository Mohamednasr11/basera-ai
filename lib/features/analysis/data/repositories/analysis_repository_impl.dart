import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/analysis_report_entity.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../datasources/analysis_remote_data_source.dart';

class AnalysisRepositoryImpl implements AnalysisRepository {
  final AnalysisRemoteDataSource remoteDataSource;

  AnalysisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, AnalysisReportEntity>> analyzeProject(String projectId) async {
    try {
      final res = await remoteDataSource.analyzeProject(projectId);
      return Right(res);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, AnalysisReportEntity>> getProjectReport(String projectId, {String lang = 'ar'}) async {
    try {
      final res = await remoteDataSource.getProjectReport(projectId, lang: lang);
      return Right(res);
    } catch (e) {
      return Left(mapDioExceptionToFailure(e));
    }
  }
}
