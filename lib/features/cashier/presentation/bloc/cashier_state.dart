part of 'cashier_bloc.dart';

sealed class CashierState extends Equatable {
  const CashierState();

  @override
  List<Object> get props => [];
}

final class CashierInitial extends CashierState {}

final class CashierLoading extends CashierState {}

final class CashierLoaded extends CashierState {
  const CashierLoaded(this.history);

  final CashierHistory history;

  @override
  List<Object> get props => [history];
}

final class CashierExporting extends CashierState {
  const CashierExporting(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object> get props => [entries];
}

final class CashierExported extends CashierState {
  const CashierExported(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object> get props => [entries];
}

/// Échec d'export : la liste reste affichée et l'export peut être relancé.
final class CashierExportFailure extends CashierState {
  const CashierExportFailure(this.entries, this.message);

  final List<CashierEntry> entries;
  final String message;

  @override
  List<Object> get props => [entries, message];
}

/// Échec de réimpression du ticket Z : la liste reste affichée, le message part en snackbar.
final class CashierPrintFailure extends CashierState {
  const CashierPrintFailure(this.entries, this.message);

  final List<CashierEntry> entries;
  final String message;

  @override
  List<Object> get props => [entries, message];
}

final class CashierFailure extends CashierState {
  const CashierFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
