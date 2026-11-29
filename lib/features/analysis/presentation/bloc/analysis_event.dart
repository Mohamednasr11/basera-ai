import 'package:equatable/equatable.dart';
import '../../domain/entities/campaign.dart';
import '../../domain/entities/product_profile.dart';

abstract class AnalysisEvent extends Equatable {
  const AnalysisEvent();

  @override
  List<Object?> get props => [];
}

class SubmitAnalysisEvent extends AnalysisEvent {
  final Campaign campaign;
  final ProductProfileEntity profile;

  const SubmitAnalysisEvent({required this.campaign, required this.profile});

  @override
  List<Object?> get props => [campaign, profile];
}
