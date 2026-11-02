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

/// Réimprime le ticket Z d'une caisse clôturée.
final class TicketZReprintRequested extends CashierEvent {
  const TicketZReprintRequested(this.closure);

  final CashierClosure closure;

  @override
  List<Object?> get props => [closure];
}
