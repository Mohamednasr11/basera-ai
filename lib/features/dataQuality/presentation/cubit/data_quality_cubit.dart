import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/data_quality_entity.dart';
import '../../domain/usecases/get_data_quality_usecase.dart';

part 'data_quality_state.dart';

class DataQualityCubit extends Cubit<DataQualityState> {
  final GetDataQualityUseCase getDataQualityUseCase;

  DataQualityCubit({required this.getDataQualityUseCase}) : super(DataQualityInitialState());

  Future<void> fetchProjectDataQuality(String projectId) async {
    emit(DataQualityLoadingState());
    final result = await getDataQualityUseCase(projectId);
    result.fold(
      (failure) => emit(DataQualityErrorState(failure.message)),
      (quality) => emit(DataQualityLoadedState(quality)),
    );
  }
}
