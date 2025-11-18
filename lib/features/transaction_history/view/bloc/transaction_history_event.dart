part of 'transaction_history_bloc.dart';

sealed class TransactionHistoryEvent extends Equatable {
  const TransactionHistoryEvent();

  @override
  List<Object> get props => [];
}

final class TransactionHistoryGetAll extends TransactionHistoryEvent {}

final class TransactionHistoryFilterByType extends TransactionHistoryEvent {
  final String value;

  const TransactionHistoryFilterByType(this.value);
}

final class TransactionHistoryFilterByDate extends TransactionHistoryEvent {
  final DateTime? value;

  const TransactionHistoryFilterByDate(this.value);
}
