part of 'cashier_bloc.dart';

sealed class CashierEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CashierInit extends CashierEvent {}

final class CashierAdd extends CashierEvent {}

final class CashierGetLast extends CashierEvent {}

final class CashierExportExcel extends CashierEvent {
  final List<Cashier> cashiers;

  CashierExportExcel(this.cashiers);
}

final class CashierExpenseExportExcel extends CashierEvent {
  final List<Expense> expenses;
  final Cashier cashier;

  CashierExpenseExportExcel(this.cashier, this.expenses);
}

final class CashierRefundExportExcel extends CashierEvent {
  final List<Refund> refunds;
  final Cashier cashier;

  CashierRefundExportExcel(this.cashier, this.refunds);
}

final class CashierPaymentExportExcel extends CashierEvent {
  final List<Payment> payments;
  final Cashier cashier;

  CashierPaymentExportExcel(this.cashier, this.payments);
}

final class CashierTotalCount extends CashierEvent {}

final class CashierGetExpense extends CashierEvent {
  final int cashierId;

  CashierGetExpense(this.cashierId);
}

final class CashierGetRefunds extends CashierEvent {
  final int cashierId;

  CashierGetRefunds(this.cashierId);
}

final class CashierGetPayments extends CashierEvent {
  final int cashierId;

  CashierGetPayments(this.cashierId);
}

final class CashierGetAmount extends CashierEvent {
  final int cashRegisterId;

  CashierGetAmount(this.cashRegisterId);
}
