part of 'dashboard_bloc.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.data, {this.isOffline = false, this.cachedAt});

  final DashboardData data;
  final bool isOffline;
  final DateTime? cachedAt;

  @override
  List<Object?> get props => [data, isOffline, cachedAt];
}

final class DashboardFailure extends DashboardState {
  const DashboardFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
