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

final class CashierFail extends CashierState {
  final String message;

  CashierFail(this.message);
}

final class CashierProvideData extends CashierState {
  final List<Cashier> cashiers;

  CashierProvideData(this.cashiers);
}

final class CashierProcess extends CashierState {}

final class CashierLoad extends CashierState {}

final class CashierLoadExpense extends CashierState {}

final class CashierLoadRefund extends CashierState {}

final class CashierLoadPayment extends CashierState {}

final class CashierProvideExpenses extends CashierState {
  final List<Expense> expenses;

  CashierProvideExpenses(this.expenses);
}

final class CashierProvideRefunds extends CashierState {
  final List<Refund> refunds;

  CashierProvideRefunds(this.refunds);
}

final class CashierProvidePayment extends CashierState {
  final List<Payment> payments;

  CashierProvidePayment(this.payments);
}

final class CashierProvideLast extends CashierState {
  final Cashier last;

  CashierProvideLast(this.last);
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
  final List<Sale> payments;

  CashierGetSpendsAndPaymentState({required this.spends, required this.payments});

  @override
  List<Object?> get props => [spends, payments];
}

final class CashierExposeExpense extends CashierState {
  final int expense;
  CashierExposeExpense({this.expense = 0});
}

final class CashierLoadAmount extends CashierState {}

final class CashierExposeAmount extends CashierState {
  final int amount;

  CashierExposeAmount({this.amount = 0});
}

final class CashierExportSuccess extends CashierState {}

final class CashierExportExpenseSuccess extends CashierState {}

final class CashierExportPaymentSuccess extends CashierState {}
