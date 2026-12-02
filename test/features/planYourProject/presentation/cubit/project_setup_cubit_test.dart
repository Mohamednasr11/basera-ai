import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/project_setup_cubit.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/project_setup_state.dart';

void main() {
  group('ProjectSetupCubit', () {
    late ProjectSetupCubit projectSetupCubit;

    setUp(() {
      projectSetupCubit = ProjectSetupCubit();
    });

    tearDown(() {
      projectSetupCubit.close();
    });

    test('initial state has stepIndex == 0 and default field gym_equipment', () {
      expect(projectSetupCubit.state.currentStepIndex, equals(0));
      expect(projectSetupCubit.state.selectedFieldId, equals('gym_equipment'));
    });

    blocTest<ProjectSetupCubit, ProjectSetupState>(
      'selectField emits updated state with new fieldId',
      build: () => projectSetupCubit,
      act: (cubit) => cubit.selectField('tech_gadgets'),
      expect: () => [
        const ProjectSetupState(selectedFieldId: 'tech_gadgets'),
      ],
    );

    blocTest<ProjectSetupCubit, ProjectSetupState>(
      'setStepIndex emits updated state with step index',
      build: () => projectSetupCubit,
      act: (cubit) => cubit.setStepIndex(1),
      expect: () => [
        const ProjectSetupState(currentStepIndex: 1),
      ],
    );
  });
}
