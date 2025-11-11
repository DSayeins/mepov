part of 'transaction_bloc.dart';

@immutable
sealed class TransactionEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CalculateAmount extends TransactionEvent {
  final List<CartData> carts;

  CalculateAmount(this.carts);
}

final class TransactionStore extends TransactionEvent {
  final Map<String, dynamic> data;

  TransactionStore(this.data);
}

final class TransactionGetAll extends TransactionEvent {
  final int cashRegisterID;

  TransactionGetAll(this.cashRegisterID);
}

final class TransactionCalculate extends TransactionEvent {
  final List<CartData> carts;

  TransactionCalculate(this.carts);
}

final class TransactionRefresh extends TransactionEvent {
  final int amount;

  TransactionRefresh(this.amount);
}

final class TransactionGetCustomers extends TransactionEvent {}
