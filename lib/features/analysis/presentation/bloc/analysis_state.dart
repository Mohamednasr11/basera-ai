import 'package:equatable/equatable.dart';
import '../../domain/entities/analysis_result.dart';

abstract class AnalysisState extends Equatable {
  const AnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisInitialState extends AnalysisState {}

class AnalysisLoadingState extends AnalysisState {}

class AnalysisSuccessState extends AnalysisState {
  final AnalysisResult result;

  const AnalysisSuccessState(this.result);

  @override
  List<Object?> get props => [result];
}

class AnalysisFailureState extends AnalysisState {
  final String message;

  const AnalysisFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
