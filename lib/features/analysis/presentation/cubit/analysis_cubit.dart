import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/analysis_report_entity.dart';
import '../../domain/usecases/analyze_project_usecase.dart';
import '../../domain/usecases/get_report_usecase.dart';

part 'analysis_state.dart';

class AnalysisCubit extends Cubit<AnalysisState> {
  final AnalyzeProjectUseCase analyzeProjectUseCase;
  final GetReportUseCase getReportUseCase;

  AnalysisCubit({
    required this.analyzeProjectUseCase,
    required this.getReportUseCase,
  }) : super(AnalysisInitialState());

  Future<void> runAnalysis(String projectId) async {
    emit(AnalysisLoadingState());
    final result = await analyzeProjectUseCase(projectId);
    result.fold(
      (failure) => emit(AnalysisErrorState(failure.message)),
      (report) => emit(AnalysisLoadedState(report)),
    );
  }

  Future<void> fetchReport(String projectId) async {
    emit(AnalysisLoadingState());
    final result = await getReportUseCase(projectId);
    result.fold(
      (failure) => emit(AnalysisErrorState(failure.message)),
      (report) => emit(AnalysisLoadedState(report)),
    );
  }
}
