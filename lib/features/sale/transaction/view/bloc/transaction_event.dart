part of 'transaction_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION EVENTS
// ─────────────────────────────────────────────

sealed class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object> get props => [];
}

/// Initialise les transactions
final class TransactionInit extends TransactionEvent {
  final int cashierId;

  const TransactionInit(this.cashierId);

  @override
  List<Object> get props => [cashierId];
}

/// Charge les transactions
final class TransactionLoad extends TransactionEvent {
  final int cashierId;

  const TransactionLoad(this.cashierId);

  @override
  List<Object> get props => [cashierId];
}

/// Filtre par type de vente (en mémoire — pas de cashierId requis)
final class TransactionFilterByType extends TransactionEvent {
  final String type;

  const TransactionFilterByType(this.type);

  @override
  List<Object> get props => [type];
}

/// Filtre par statut (en mémoire — pas de cashierId requis)
final class TransactionFilterByStatus extends TransactionEvent {
  final String status;

  const TransactionFilterByStatus(this.status);

  @override
  List<Object> get props => [status];
}

/// Recherche par client (en mémoire — pas de cashierId requis)
final class TransactionSearchByCustomer extends TransactionEvent {
  final int customerId;

  const TransactionSearchByCustomer(this.customerId);

  @override
  List<Object> get props => [customerId];
}

/// Charge les clients
final class TransactionLoadCustomers extends TransactionEvent {
  const TransactionLoadCustomers();
}

/// Rafraîchit les données
final class TransactionRefresh extends TransactionEvent {
  final int cashierId;

  const TransactionRefresh(this.cashierId);

  @override
  List<Object> get props => [cashierId];
}
