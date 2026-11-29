part of 'analysis_cubit.dart';

abstract class AnalysisState extends Equatable {
  const AnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisInitialState extends AnalysisState {}

class AnalysisLoadingState extends AnalysisState {}

class AnalysisLoadedState extends AnalysisState {
  final AnalysisReportEntity report;

  const AnalysisLoadedState(this.report);

  @override
  List<Object?> get props => [report];
}

class AnalysisErrorState extends AnalysisState {
  final String message;

  const AnalysisErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
