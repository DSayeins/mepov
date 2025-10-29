part of 'cashier_bloc.dart';

sealed class CashierState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CashierInitial extends CashierState {}

final class CashierUpdated extends CashierState {
  final List<Cashier> cashiers;
  final Map<String, dynamic> map;

  CashierUpdated(this.cashiers, this.map);
}

final class CashierError extends CashierState {
  final String message;

  CashierError(this.message);
}

final class CashierLoad extends CashierState {}

final class CashierFetchLast extends CashierState {
  final Cashier last;

  CashierFetchLast(this.last);
}

final class CashierTotalDisplay extends CashierState {
  final int total;
  final int spent;

  CashierTotalDisplay(this.total, this.spent);
}

final class CashierSuccess extends CashierState {
  final String message;

  CashierSuccess(this.message);
}

final class CashierGetSpendsAndPaymentState extends CashierState {
  final List<Expense> spends;
  final List<Payment> payments;

  CashierGetSpendsAndPaymentState(
      {required this.spends, required this.payments});

  @override
  List<Object?> get props => [spends, payments];
}

final class CashierLoadSpent extends CashierState {}

final class CashierExposeSpent extends CashierState {}
