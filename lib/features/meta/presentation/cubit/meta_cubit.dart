import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/field_catalog_entity.dart';
import '../../domain/usecases/get_meta_usecase.dart';

part 'meta_state.dart';

class MetaCubit extends Cubit<MetaState> {
  final GetMetaUseCase getMetaUseCase;

  MetaCubit({required this.getMetaUseCase}) : super(MetaInitialState());

  Future<void> fetchMeta() async {
    emit(MetaLoadingState());
    final result = await getMetaUseCase(NoParams());
    result.fold(
      (failure) => emit(MetaErrorState(failure.message)),
      (catalog) => emit(MetaLoadedState(catalog)),
    );
  }
}
