import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/wizard_cubit.dart';
import 'package:bassera_ai/features/planYourProject/presentation/cubit/wizard_state.dart';

void main() {
  group('WizardCubit', () {
    late WizardCubit wizardCubit;

    setUp(() {
      wizardCubit = WizardCubit();
    });

    tearDown(() {
      wizardCubit.close();
    });

    test('initial state has activeStep == 1', () {
      expect(wizardCubit.state.activeStep, equals(1));
    });

    blocTest<WizardCubit, WizardState>(
      'nextStep increments activeStep by 1',
      build: () => wizardCubit,
      act: (cubit) => cubit.nextStep(),
      expect: () => [
        const WizardState(activeStep: 2),
      ],
    );

    blocTest<WizardCubit, WizardState>(
      'toggleNumbersUnknown toggles numbersUnknown boolean flag',
      build: () => wizardCubit,
      act: (cubit) => cubit.toggleNumbersUnknown(),
      expect: () => [
        const WizardState(numbersUnknown: true),
      ],
    );
  });
}
