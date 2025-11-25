part of 'dashboard_bloc.dart';

sealed class DashboardEvent {}

final class DashboardInit extends DashboardEvent {}

final class DashboardInitOutofstock extends DashboardEvent {}

final class DashboardInitLastSale extends DashboardEvent {}
