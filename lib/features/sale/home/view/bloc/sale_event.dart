part of 'sale_bloc.dart';

sealed class SaleEvent extends Equatable {
  const SaleEvent();

  @override
  List<Object> get props => [];
}

final class SaleCalculate extends SaleEvent {
  final List<CartData> carts;

  const SaleCalculate(this.carts);
}

final class SaleStoreTransaction extends SaleEvent {
  final Map<String, dynamic> data;

  const SaleStoreTransaction(this.data);
}

final class SaleStoreRefund extends SaleEvent {
  final Map<String, dynamic> data;

  const SaleStoreRefund(this.data);
}

final class SaleStoreCredit extends SaleEvent {
  final Map<String, dynamic> data;

  const SaleStoreCredit(this.data);
}

final class SaleStoreExpense extends SaleEvent {
  final Map<String, dynamic> data;

  const SaleStoreExpense(this.data);
}
