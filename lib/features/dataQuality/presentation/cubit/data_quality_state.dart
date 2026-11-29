part of 'data_quality_cubit.dart';

abstract class DataQualityState extends Equatable {
  const DataQualityState();

  @override
  List<Object?> get props => [];
}

class DataQualityInitialState extends DataQualityState {}

class DataQualityLoadingState extends DataQualityState {}

class DataQualityLoadedState extends DataQualityState {
  final DataQualityEntity quality;

  const DataQualityLoadedState(this.quality);

  @override
  List<Object?> get props => [quality];
}

class DataQualityErrorState extends DataQualityState {
  final String message;

  const DataQualityErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
