part of 'transaction_bloc.dart';

@immutable
sealed class TransactionState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class TransactionInitial extends TransactionState {}

final class TransactionUpdated extends TransactionState {
  final int amount;

  TransactionUpdated(this.amount);

  @override
  List<Object?> get props => [amount];
}

final class TransactionFail extends TransactionState {
  final String message;

  TransactionFail(this.message);
}

final class TransactionProcess extends TransactionState {}

final class TransactionSuccess extends TransactionState {}

final class TransactionProvideData extends TransactionState {
  final List<Transaction> payments;

  TransactionProvideData(this.payments);
}

final class TransactionLoad extends TransactionState {}

final class TransactionLoadCustomers extends TransactionState {}

final class TransactionProvideCustomers extends TransactionState {
  final List<Customer> customers;

  TransactionProvideCustomers(this.customers);
}
