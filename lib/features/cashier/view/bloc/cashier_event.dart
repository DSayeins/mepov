part of 'cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER EVENTS
// ─────────────────────────────────────────────

sealed class CashierEvent extends Equatable {
  const CashierEvent();

  @override
  List<Object?> get props => [];
}

// ─── INITIALISATION & FILTRES ────────────────

final class CashierInit extends CashierEvent {}

final class CashierFilter extends CashierEvent {
  const CashierFilter({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  @override
  List<Object?> get props => [start, end];
}

// ─── DONNÉES CAISSE ──────────────────────────

final class CashierGetExpense extends CashierEvent {
  const CashierGetExpense(this.cashierId);

  final int cashierId;

  @override
  List<Object?> get props => [cashierId];
}

final class CashierGetRefunds extends CashierEvent {
  const CashierGetRefunds(this.cashierId);

  final int cashierId;

  @override
  List<Object?> get props => [cashierId];
}

final class CashierGetPayments extends CashierEvent {
  const CashierGetPayments(this.cashierId);

  final int cashierId;

  @override
  List<Object?> get props => [cashierId];
}

final class CashierGetPaymentSummary extends CashierEvent {
  const CashierGetPaymentSummary(this.cashierId);

  final int cashierId;

  @override
  List<Object?> get props => [cashierId];
}

final class CashierGetSale extends CashierEvent {
  const CashierGetSale(this.saleId);

  final int saleId;

  @override
  List<Object?> get props => [saleId];
}

final class CashierGetSaleItems extends CashierEvent {
  const CashierGetSaleItems(this.saleId);

  final int saleId;

  @override
  List<Object?> get props => [saleId];
}

// ─── EXPORTS EXCEL ───────────────────────────

final class CashierExportExcel extends CashierEvent {
  const CashierExportExcel(this.cashiers);

  final List<Cashier> cashiers;

  @override
  List<Object?> get props => [cashiers];
}

final class CashierExportExpenses extends CashierEvent {
  const CashierExportExpenses(this.cashier, this.expenses);

  final Cashier cashier;
  final List<Expense> expenses;

  @override
  List<Object?> get props => [cashier, expenses];
}

final class CashierExportRefunds extends CashierEvent {
  const CashierExportRefunds(this.cashier, this.refunds);

  final Cashier cashier;
  final List<Refund> refunds;

  @override
  List<Object?> get props => [cashier, refunds];
}

final class CashierExportSales extends CashierEvent {
  const CashierExportSales(this.cashier, this.sales);

  final Cashier cashier;
  final List<Sale> sales;

  @override
  List<Object?> get props => [cashier, sales];
}

final class CashierExportPayments extends CashierEvent {
  const CashierExportPayments(this.cashier, this.payments);

  final Cashier cashier;
  final List<Payment> payments;

  @override
  List<Object?> get props => [cashier, payments];
}

final class CashierExportProductSummary extends CashierEvent {
  const CashierExportProductSummary({this.start, this.end});

  final DateTime? start;
  final DateTime? end;

  @override
  List<Object?> get props => [start, end];
}

// ─── OUVERTURE / CLÔTURE ─────────────────────

final class CashierSetOpeningBalance extends CashierEvent {
  const CashierSetOpeningBalance({required this.cashierId, required this.amount});

  final int cashierId;
  final int amount;

  @override
  List<Object?> get props => [cashierId, amount];
}

final class CashierCloseCashier extends CashierEvent {
  const CashierCloseCashier({required this.cashierId, required this.physicalCount});

  final int cashierId;
  final int physicalCount;

  @override
  List<Object?> get props => [cashierId, physicalCount];
}
