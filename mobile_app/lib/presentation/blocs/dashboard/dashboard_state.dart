part of 'dashboard_bloc.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.stats);
  final DashboardStats stats;
  @override
  List<Object?> get props => [stats];
}

class DashboardFailure extends DashboardState {
  const DashboardFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
