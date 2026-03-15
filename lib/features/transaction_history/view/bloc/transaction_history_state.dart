part of 'transaction_history_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY STATES
// ─────────────────────────────────────────────

sealed class TransactionHistoryState extends Equatable {
  const TransactionHistoryState();

  @override
  List<Object> get props => [];
}

/// État initial
final class TransactionHistoryInitial extends TransactionHistoryState {
  const TransactionHistoryInitial();
}

/// Chargement en cours
final class TransactionHistoryLoading extends TransactionHistoryState {
  const TransactionHistoryLoading();
}

/// Données chargées avec succès
final class TransactionHistoryLoaded extends TransactionHistoryState {
  final List<TransactionHistory> transactions;

  const TransactionHistoryLoaded({required this.transactions});

  @override
  List<Object> get props => [transactions];
}

/// Erreur survenue
final class TransactionHistoryError extends TransactionHistoryState {
  final String message;

  const TransactionHistoryError(this.message);

  @override
  List<Object> get props => [message];
}

/// Export en cours
final class TransactionHistoryExporting extends TransactionHistoryState {
  const TransactionHistoryExporting();
}

/// Export terminé avec succès
final class TransactionHistoryExported extends TransactionHistoryState {
  const TransactionHistoryExported();
}
