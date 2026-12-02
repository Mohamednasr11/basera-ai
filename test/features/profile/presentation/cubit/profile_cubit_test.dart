import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bassera_ai/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bassera_ai/features/profile/presentation/cubit/profile_state.dart';

void main() {
  group('ProfileCubit', () {
    late ProfileCubit profileCubit;

    setUp(() {
      profileCubit = ProfileCubit();
    });

    tearDown(() {
      profileCubit.close();
    });

    test('initial state has selectedCurrency == EGP', () {
      expect(profileCubit.state.selectedCurrency, equals('EGP'));
    });

    blocTest<ProfileCubit, ProfileState>(
      'toggleCurrency switches currency between EGP and USD',
      build: () => profileCubit,
      act: (cubit) => cubit.toggleCurrency(),
      expect: () => [
        const ProfileState(selectedCurrency: 'USD'),
      ],
    );
  });
}
