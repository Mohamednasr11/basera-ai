import 'package:dartz/dartz.dart';
import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/campaign.dart';
import '../../domain/entities/product_profile.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../datasources/analysis_remote_data_source.dart';

class AnalysisRepositoryImpl implements AnalysisRepository {
  final AnalysisRemoteDataSource remoteDataSource;

  AnalysisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, AnalysisResult>> analyzeCampaign({
    required Campaign campaign,
    required ProductProfileEntity profile,
  }) async {
    try {
      final body = {
        'main_category': campaign.mainCategory,
        'country': 'EG',
        'currency': campaign.currency,
        'unit_price': campaign.unitPrice,
        'unit_cost': campaign.unitCost,
        'product_profile': {
          'product_description': profile.productDescription,
          'target_audience': profile.targetAudience,
          'problem_solved': profile.problemSolved,
          'prototype_status': profile.prototypeStatus,
        }
      };

      final resultModel = await remoteDataSource.analyzeCampaign(body);
      return Right(resultModel.toEntity());
    } catch (e) {
      return Left(ErrorHandler.handleException(e is Exception ? e : Exception(e.toString())));
    }
  }
}
