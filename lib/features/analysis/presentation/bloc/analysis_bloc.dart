  import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/prediction_repository.dart';
import 'analysis_event.dart';
import 'analysis_state.dart';

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  final PredictionRepository predictionRepository;
  CancelToken? _cancelToken;

  AnalysisBloc({required this.predictionRepository}) : super(const AnalysisState()) {
    on<AnalysisStarted>(_onAnalysisStarted, transformer: droppable());
    on<AnalysisRetried>(_onAnalysisRetried, transformer: restartable());
    on<PdfExportRequested>(_onPdfExportRequested, transformer: droppable());
  }

  Future<void> _onAnalysisStarted(AnalysisStarted event, Emitter<AnalysisState> emit) async {
    _cancelToken?.cancel();
    _cancelToken = CancelToken();

    emit(state.copyWith(status: AnalysisStatus.loading));
    final result = await predictionRepository.analyzeProject(event.projectId, cancelToken: _cancelToken);

    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: AnalysisStatus.failure, errorMessage: failure.message)),
      (report) => emit(state.copyWith(status: AnalysisStatus.success, report: report)),
    );
  }

  Future<void> _onAnalysisRetried(AnalysisRetried event, Emitter<AnalysisState> emit) async {
    _cancelToken?.cancel();
    _cancelToken = CancelToken();

    emit(state.copyWith(status: AnalysisStatus.loading));
    final result = await predictionRepository.analyzeProject(event.projectId, cancelToken: _cancelToken);

    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: AnalysisStatus.failure, errorMessage: failure.message)),
      (report) => emit(state.copyWith(status: AnalysisStatus.success, report: report)),
    );
  }

  Future<void> _onPdfExportRequested(PdfExportRequested event, Emitter<AnalysisState> emit) async {
    emit(state.copyWith(isPdfExporting: true));
    await Future.delayed(const Duration(milliseconds: 300));
    if (!isClosed) {
      emit(state.copyWith(isPdfExporting: false));
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel();
    return super.close();
  }
}
