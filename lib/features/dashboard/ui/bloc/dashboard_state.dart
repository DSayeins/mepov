part of 'dashboard_bloc.dart';

@immutable
sealed class DashboardState {}

final class DashboardInitial extends DashboardState {}

final class DashboardLoad extends DashboardState {}

final class DashboardValue extends DashboardState {
  final CashRegister? register;
  final int count;

  DashboardValue(this.register, this.count);
}

final class DashboardExceptionCatch extends DashboardState {
  final String message;

  DashboardExceptionCatch(this.message);
}
