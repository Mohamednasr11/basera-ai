import 'package:equatable/equatable.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  final int selectedTabIndex;
  final DashboardStatus status;

  const DashboardState({
    this.selectedTabIndex = 0,
    this.status = DashboardStatus.initial,
  });

  DashboardState copyWith({
    int? selectedTabIndex,
    DashboardStatus? status,
  }) {
    return DashboardState(
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [selectedTabIndex, status];
}
