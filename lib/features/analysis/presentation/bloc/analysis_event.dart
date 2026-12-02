import 'package:equatable/equatable.dart';

abstract class AnalysisEvent extends Equatable {
  const AnalysisEvent();

  @override
  List<Object?> get props => [];
}

class AnalysisStarted extends AnalysisEvent {
  final String projectId;
  const AnalysisStarted(this.projectId);

  @override
  List<Object?> get props => [projectId];
}

class AnalysisRetried extends AnalysisEvent {
  final String projectId;
  const AnalysisRetried(this.projectId);

  @override
  List<Object?> get props => [projectId];
}

class PdfExportRequested extends AnalysisEvent {
  final String projectId;
  const PdfExportRequested(this.projectId);

  @override
  List<Object?> get props => [projectId];
}
