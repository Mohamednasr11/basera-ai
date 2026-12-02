import 'package:equatable/equatable.dart';

enum ProfileStatus { initial, loading, success, failure }

class ProfileState extends Equatable {
  final String selectedCurrency;
  final ProfileStatus status;

  const ProfileState({
    this.selectedCurrency = 'EGP',
    this.status = ProfileStatus.initial,
  });

  ProfileState copyWith({
    String? selectedCurrency,
    ProfileStatus? status,
  }) {
    return ProfileState(
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [selectedCurrency, status];
}
