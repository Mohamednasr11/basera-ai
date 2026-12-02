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

  @override
  List<Object?> get props => [analysisId, generatedAt, modelVersion, prediction, verdict];
}
