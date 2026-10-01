part of 'cashier_bloc.dart';

sealed class CashierEvent extends Equatable {
  const CashierEvent();

  @override
  List<Object?> get props => [];
}

/// Charge la caisse sur la période [from] (inclus) – [to] (exclu) ; sans borne, tout l'historique.
final class LoadCashierRequested extends CashierEvent {
  const LoadCashierRequested({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}

final class ExportCashierRequested extends CashierEvent {
  const ExportCashierRequested(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object?> get props => [entries];
}
