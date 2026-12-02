import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/analysis_report_entity.dart';
import '../../domain/repositories/prediction_repository.dart';
import '../datasources/analysis_remote_data_source.dart';

class PredictionRepositoryImpl implements PredictionRepository {
  final AnalysisRemoteDataSource remoteDataSource;

  PredictionRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, AnalysisReportEntity>> analyzeProject(
    String projectId, {
    CancelToken? cancelToken,
  }) async {
    try {
      final res = await remoteDataSource.analyzeProject(projectId);
      return Right(res);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        return const Left(TimeoutFailure());
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message ?? 'حدث خطأ في معالجة التنبؤات'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AnalysisReportEntity>> getProjectReport(
    String projectId, {
    String lang = 'ar',
    CancelToken? cancelToken,
  }) async {
    try {
      final res = await remoteDataSource.getProjectReport(projectId, lang: lang);
      return Right(res);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        return const Left(TimeoutFailure());
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message ?? 'حدث خطأ في استرجاع تقرير المشروع'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
