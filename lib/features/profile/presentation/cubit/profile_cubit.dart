import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(const ProfileState());

  void toggleCurrency() {
    if (isClosed) return;
    final nextCurrency = state.selectedCurrency == 'EGP' ? 'USD' : 'EGP';
    emit(state.copyWith(selectedCurrency: nextCurrency));
  }

  void selectCurrency(String currency) {
    if (state.selectedCurrency != currency && !isClosed) {
      emit(state.copyWith(selectedCurrency: currency));
    }
  }
}
