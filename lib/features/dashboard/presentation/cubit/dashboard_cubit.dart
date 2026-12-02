import 'package:flutter_bloc/flutter_bloc.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(const DashboardState());

  void selectTab(int index) {
    if (state.selectedTabIndex != index && !isClosed) {
      emit(state.copyWith(selectedTabIndex: index));
    }
  }
}
