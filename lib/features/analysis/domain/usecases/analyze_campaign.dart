import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/campaign.dart';
import '../entities/product_profile.dart';
import '../entities/analysis_result.dart';
import '../repositories/analysis_repository.dart';

class AnalyzeCampaignParams extends Equatable {
  final Campaign campaign;
  final ProductProfileEntity profile;

  const AnalyzeCampaignParams({required this.campaign, required this.profile});

  @override
  List<Object?> get props => [campaign, profile];
}

class AnalyzeCampaign implements UseCase<AnalysisResult, AnalyzeCampaignParams> {
  final AnalysisRepository repository;

  AnalyzeCampaign(this.repository);

  @override
  Future<Either<Failure, AnalysisResult>> call(AnalyzeCampaignParams params) async {
    return await repository.analyzeCampaign(
      campaign: params.campaign,
      profile: params.profile,
    );
  }
}
