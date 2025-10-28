part of 'app_bloc.dart';

sealed class AppState extends Equatable {
  const AppState();

  @override
  List<Object> get props => [];
}

final class AppInitial extends AppState {}

final class AppDisplayDashboard extends AppState {}

final class AppDisplayProduct extends AppState {}

final class AppDisplaySale extends AppState {}

final class AppDisplayStock extends AppState {}

final class AppDisplayStatistic extends AppState {}

final class AppDisplayCashRegister extends AppState {}

final class AppDisplaySpent extends AppState {}

final class AppDisplayBringBackScreen extends AppState {}
