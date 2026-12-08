import 'package:equatable/equatable.dart';

class NextActionEntity extends Equatable {
  final String how;
  final String howEn;
  final String timeEstimate;
  final String doneWhen;

  const NextActionEntity({
    required this.how,
    required this.howEn,
    required this.timeEstimate,
    required this.doneWhen,
  });

  @override
  List<Object?> get props => [how, howEn, timeEstimate, doneWhen];
}

class VerdictEntity extends Equatable {
  final String status;
  final List<dynamic> blockers;
  final List<NextActionEntity> nextActions;

  const VerdictEntity({
    required this.status,
    required this.blockers,
    required this.nextActions,
  });

  @override
  List<Object?> get props => [status, blockers, nextActions];
}

class AnalysisReportEntity extends Equatable {
  final String analysisId;
  final String generatedAt;
  final String modelVersion;
  final Map<String, dynamic> prediction;
  final VerdictEntity verdict;

  const AnalysisReportEntity({
    required this.analysisId,
    required this.generatedAt,
    required this.modelVersion,
    required this.prediction,
    required this.verdict,
  });

  String get rawPrediction => prediction['prediction']?.toString() ?? 'Likely to Succeed';

  String get localizedPrediction {
    final raw = rawPrediction;
    if (raw == 'Likely to Succeed') {
      return 'مؤشر النموذج: احتمال مرجعي للنجاح';
    } else if (raw == 'Unlikely to Succeed') {
      return 'مؤشر النموذج: احتمال مرجعي للفشل';
    }
    return raw;
  }

  double? get modelScore {
    final score = prediction['model_score'];
    if (score is num) return score.toDouble();
    return null;
  }

  String get scoreType => prediction['score_type']?.toString() ?? 'uncalibrated_score';

  String get disclaimerAr {
    final disclaimerMap = prediction['disclaimer'];
    if (disclaimerMap is Map) {
      return disclaimerMap['ar']?.toString() ?? 'درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.';
    }
    return 'درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.';
  }

  Map<String, dynamic>? get modelFinding {
    final finding = prediction['model_finding'];
    if (finding is Map<String, dynamic>) return finding;
    return null;
  }

  Map<String, dynamic> get featureImportance {
    final finding = modelFinding;
    if (finding != null && finding['feature_importance'] is Map) {
      return Map<String, dynamic>.from(finding['feature_importance']);
    }
    return {};
  }

  List<String> get warnings {
    final w = prediction['warnings'];
    if (w is List) return w.map((e) => e.toString()).toList();
    return [];
  }

  List<String> get defaultsApplied {
    final d = prediction['defaults_applied'];
    if (d is List) return d.map((e) => e.toString()).toList();
    return [];
  }

  Map<String, dynamic> get assumptions {
    final a = prediction['assumptions'];
    if (a is Map) return Map<String, dynamic>.from(a);
    return {};
  }

  bool get isCountryNotInTrainingData => warnings.contains('country_not_in_training_data');

  @override
  List<Object?> get props => [analysisId, generatedAt, modelVersion, prediction, verdict];
}
