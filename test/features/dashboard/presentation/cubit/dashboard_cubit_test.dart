import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bassera_ai/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:bassera_ai/features/dashboard/presentation/cubit/dashboard_state.dart';

void main() {
  group('DashboardCubit', () {
    late DashboardCubit dashboardCubit;

    setUp(() {
      dashboardCubit = DashboardCubit();
    });

    tearDown(() {
      dashboardCubit.close();
    });

    test('initial state has selectedTabIndex == 0', () {
      expect(dashboardCubit.state.selectedTabIndex, equals(0));
      expect(dashboardCubit.state.status, equals(DashboardStatus.initial));
    });

    blocTest<DashboardCubit, DashboardState>(
      'emits new state with updated selectedTabIndex when selectTab is called',
      build: () => dashboardCubit,
      act: (cubit) => cubit.selectTab(1),
      expect: () => [
        const DashboardState(selectedTabIndex: 1, status: DashboardStatus.initial),
      ],
    );
  });
}
