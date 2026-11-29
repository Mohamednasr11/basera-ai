import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/campaign.dart';
import '../entities/product_profile.dart';
import '../entities/analysis_result.dart';

abstract class AnalysisRepository {
  Future<Either<Failure, AnalysisResult>> analyzeCampaign({
    required Campaign campaign,
    required ProductProfileEntity profile,
  });
}
