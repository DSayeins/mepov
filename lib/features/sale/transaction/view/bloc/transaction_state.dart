part of 'transaction_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION STATES
// ─────────────────────────────────────────────

sealed class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object> get props => [];
}

/// État initial
final class TransactionInitial extends TransactionState {
  const TransactionInitial();
}

/// Chargement des transactions en cours
final class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

/// Chargement des clients en cours
final class TransactionLoadingCustomers extends TransactionState {
  const TransactionLoadingCustomers();
}

/// Transactions chargées avec succès
final class TransactionLoaded extends TransactionState {
  final List<Sale> sales;

  const TransactionLoaded({required this.sales});

  @override
  List<Object> get props => [sales];
}

/// Clients chargés avec succès
final class TransactionCustomersLoaded extends TransactionState {
  final List<Customer> customers;

  const TransactionCustomersLoaded({required this.customers});

  @override
  List<Object> get props => [customers];
}

/// Erreur survenue
final class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object> get props => [message];
}
