import 'package:equatable/equatable.dart';

class AnalysisResult extends Equatable {
  final String overallAssessment;
  final int dataQualityScore;
  final List<String> recommendations;

  const AnalysisResult({
    required this.overallAssessment,
    required this.dataQualityScore,
    required this.recommendations,
  });

  @override
  List<Object?> get props => [overallAssessment, dataQualityScore, recommendations];
}
