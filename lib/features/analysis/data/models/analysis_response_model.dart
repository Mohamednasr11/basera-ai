import '../../domain/entities/analysis_result.dart';

class AnalysisResponseModel {
  final String overallAssessment;
  final int dataQualityScore;
  final List<String> recommendations;

  AnalysisResponseModel({
    required this.overallAssessment,
    required this.dataQualityScore,
    required this.recommendations,
  });

  factory AnalysisResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['models'] ?? {};
    final quality = data['data_quality'] ?? {};
    return AnalysisResponseModel(
      overallAssessment: data['overall_assessment'] ?? 'Needs More Information',
      dataQualityScore: quality['data_quality_score'] ?? 55,
      recommendations: (data['recommendations'] as List<dynamic>?)
              ?.map((e) => (e['issue_title'] ?? '').toString())
              .toList() ??
          [],
    );
  }

  AnalysisResult toEntity() {
    return AnalysisResult(
      overallAssessment: overallAssessment,
      dataQualityScore: dataQualityScore,
      recommendations: recommendations,
    );
  }
}
