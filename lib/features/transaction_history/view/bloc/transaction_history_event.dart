part of 'transaction_history_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY EVENTS
// ─────────────────────────────────────────────

sealed class TransactionHistoryEvent extends Equatable {
  const TransactionHistoryEvent();

  @override
  List<Object> get props => [];
}

/// Initialise et charge les transactions
final class TransactionHistoryInit extends TransactionHistoryEvent {
  const TransactionHistoryInit();
}

/// Charge toutes les transactions
final class TransactionHistoryLoad extends TransactionHistoryEvent {
  const TransactionHistoryLoad();
}

/// Filtre par type de transaction
final class TransactionHistoryFilterByType extends TransactionHistoryEvent {
  final String type;

  const TransactionHistoryFilterByType(this.type);

  @override
  List<Object> get props => [type];
}

/// Filtre par date
final class TransactionHistoryFilterByDate extends TransactionHistoryEvent {
  final DateTime date;

  const TransactionHistoryFilterByDate(this.date);

  @override
  List<Object> get props => [date];
}

/// Filtre par statut
final class TransactionHistoryFilterByStatus extends TransactionHistoryEvent {
  final String status;

  const TransactionHistoryFilterByStatus(this.status);

  @override
  List<Object> get props => [status];
}

/// Recherche par client
final class TransactionHistorySearchByClient extends TransactionHistoryEvent {
  final String query;

  const TransactionHistorySearchByClient(this.query);

  @override
  List<Object> get props => [query];
}

/// Filtre par plage de dates
final class TransactionHistoryFilterByDateRange extends TransactionHistoryEvent {
  final DateTime start;
  final DateTime end;

  const TransactionHistoryFilterByDateRange(this.start, this.end);

  @override
  List<Object> get props => [start, end];
}

/// Rafraîchit les données
final class TransactionHistoryRefresh extends TransactionHistoryEvent {
  const TransactionHistoryRefresh();
}

/// Exporte les transactions vers Excel
final class TransactionHistoryExport extends TransactionHistoryEvent {
  final List<TransactionHistory> transactions;

  const TransactionHistoryExport(this.transactions);

  @override
  List<Object> get props => [transactions];
}
