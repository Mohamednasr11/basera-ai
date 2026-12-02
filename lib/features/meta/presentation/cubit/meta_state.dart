part of 'meta_cubit.dart';

abstract class MetaState extends Equatable {
  const MetaState();

  @override
  List<Object?> get props => [];
}

class MetaInitialState extends MetaState {}

class MetaLoadingState extends MetaState {}

class MetaLoadedState extends MetaState {
  final FieldCatalogEntity catalog;

  const MetaLoadedState(this.catalog);

  @override
  List<Object?> get props => [catalog];
}

class MetaErrorState extends MetaState {
  final String message;

  const MetaErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
