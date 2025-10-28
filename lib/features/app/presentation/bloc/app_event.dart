part of 'app_bloc.dart';

sealed class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object> get props => [];
}

final class OnDisplayDashboard extends AppEvent {}

final class OnDisplayProduct extends AppEvent {}

final class OnDisplaySale extends AppEvent {}

final class OnDisplayStock extends AppEvent {}

final class OnDisplaySetting extends AppEvent {}

final class OnDisplayCashRegister extends AppEvent {}

final class OnDisplaySpent extends AppEvent {}

final class OnDisplayBringBackScreen extends AppEvent {}
