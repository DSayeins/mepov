part of 'app_bloc.dart';

sealed class AppState extends Equatable {
  const AppState();

  @override
  List<Object> get props => [];
}

final class AppInitial extends AppState {}

final class AppLoad extends AppState {}

final class AppFail extends AppState {
  final String message;

  const AppFail(this.message);
}

final class AppSuccess extends AppState {}

final class AppProvideCashier extends AppState {
  final Cashier cashier;
  const AppProvideCashier(this.cashier);
}

/// Émis quand la caisse du jour vient d'être créée et que le fond d'ouverture n'a pas encore été saisi.
final class AppNeedsOpeningBalance extends AppState {
  final Cashier cashier;
  const AppNeedsOpeningBalance(this.cashier);

  @override
  List<Object> get props => [cashier];
}
