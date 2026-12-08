import '../../domain/entities/analysis_report_entity.dart';

class NextActionModel extends NextActionEntity {
  const NextActionModel({
    required super.how,
    required super.howEn,
    required super.timeEstimate,
    required super.doneWhen,
  });

  factory NextActionModel.fromJson(Map<String, dynamic> json) {
    return NextActionModel(
      how: json['how'] ?? '',
      howEn: json['how_en'] ?? '',
      timeEstimate: json['time_estimate'] ?? '',
      doneWhen: json['done_when'] ?? '',
    );
  }
}

class VerdictModel extends VerdictEntity {
  const VerdictModel({
    required super.status,
    required super.blockers,
    required super.nextActions,
  });

  factory VerdictModel.fromJson(Map<String, dynamic> json) {
    final actions = (json['next_actions'] as List<dynamic>?) ?? [];
    return VerdictModel(
      status: json['status'] ?? 'ready',
      blockers: json['blockers'] ?? [],
      nextActions: actions.map((e) => NextActionModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class AnalysisReportModel extends AnalysisReportEntity {
  const AnalysisReportModel({
    required super.analysisId,
    required super.generatedAt,
    required super.modelVersion,
    required super.prediction,
    required super.verdict,
  });

  factory AnalysisReportModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final prediction = (data['prediction'] as Map<String, dynamic>?) ?? {};
    final metrics = (prediction['decision_metrics'] as Map<String, dynamic>?) ?? {};
    final verdictMap = (metrics['verdict'] as Map<String, dynamic>?) ?? {};

    return AnalysisReportModel(
      analysisId: data['analysis_id']?.toString() ?? '',
      generatedAt: data['generated_at']?.toString() ?? '',
      modelVersion: data['model_version']?.toString() ?? '2.0.0',
      prediction: prediction,
      verdict: VerdictModel.fromJson(verdictMap),
    );
  }
}
