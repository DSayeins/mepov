part of 'transaction_history_bloc.dart';

sealed class TransactionHistoryState extends Equatable {
  const TransactionHistoryState();

  @override
  List<Object> get props => [];
}

final class TransactionHistoryInitial extends TransactionHistoryState {}

final class TransactionHistoryLoad extends TransactionHistoryState {}

final class TransactionHistoryProvide extends TransactionHistoryState {
  final List<TransactionHistory> transactions;

  const TransactionHistoryProvide(this.transactions);
}

final class TransactionHistorySuccess extends TransactionHistoryState {}

final class TransactionHistoryFail extends TransactionHistoryState {
  final String message;

  const TransactionHistoryFail(this.message);
}
