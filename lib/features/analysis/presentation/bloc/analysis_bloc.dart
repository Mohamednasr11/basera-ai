import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/analyze_campaign.dart';
import 'analysis_event.dart';
import 'analysis_state.dart';

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  final AnalyzeCampaign analyzeCampaignUseCase;

  AnalysisBloc({required this.analyzeCampaignUseCase}) : super(AnalysisInitialState()) {
    on<SubmitAnalysisEvent>((event, emit) async {
      emit(AnalysisLoadingState());
      final result = await analyzeCampaignUseCase(
        AnalyzeCampaignParams(campaign: event.campaign, profile: event.profile),
      );
      result.fold(
        (failure) => emit(AnalysisFailureState(failure.message)),
        (analysisResult) => emit(AnalysisSuccessState(analysisResult)),
      );
    });
  }
}
