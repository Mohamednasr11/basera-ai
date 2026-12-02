import 'package:equatable/equatable.dart';
import '../../domain/entities/analysis_report_entity.dart';

enum AnalysisStatus { initial, loading, success, failure }

class AnalysisState extends Equatable {
  final AnalysisStatus status;
  final AnalysisReportEntity? report;
  final String errorMessage;
  final bool isPdfExporting;

  const AnalysisState({
    this.status = AnalysisStatus.initial,
    this.report,
    this.errorMessage = '',
    this.isPdfExporting = false,
  });

  AnalysisState copyWith({
    AnalysisStatus? status,
    AnalysisReportEntity? report,
    String? errorMessage,
    bool? isPdfExporting,
  }) {
    return AnalysisState(
      status: status ?? this.status,
      report: report ?? this.report,
      errorMessage: errorMessage ?? this.errorMessage,
      isPdfExporting: isPdfExporting ?? this.isPdfExporting,
    );
  }

  @override
  List<Object?> get props => [status, report, errorMessage, isPdfExporting];
}
