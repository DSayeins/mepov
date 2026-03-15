part of 'cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER STATES
// ─────────────────────────────────────────────

sealed class CashierState extends Equatable {
  const CashierState();

  @override
  List<Object?> get props => [];
}

// ─── INITIAL ─────────────────────────────────

final class CashierInitial extends CashierState {}

// ─── CHARGEMENT ──────────────────────────────

final class CashierLoading extends CashierState {}

final class CashierExpensesLoading extends CashierState {}

final class CashierRefundsLoading extends CashierState {}

final class CashierPaymentsLoading extends CashierState {}

final class CashierPaymentSummaryLoading extends CashierState {}

final class CashierSaleLoading extends CashierState {}

final class CashierSaleItemsLoading extends CashierState {}

final class CashierExporting extends CashierState {}

// ─── DONNÉES CHARGÉES ────────────────────────

final class CashierDataLoaded extends CashierState {
  const CashierDataLoaded(this.cashiers, {this.start, this.end});

  final List<Cashier> cashiers;
  final DateTime? start;
  final DateTime? end;

  @override
  List<Object?> get props => [cashiers, start, end];
}

final class CashierExpensesLoaded extends CashierState {
  const CashierExpensesLoaded(this.expenses);

  final List<Expense> expenses;

  @override
  List<Object?> get props => [expenses];
}

final class CashierRefundsLoaded extends CashierState {
  const CashierRefundsLoaded(this.refunds);

  final List<Refund> refunds;

  @override
  List<Object?> get props => [refunds];
}

final class CashierPaymentsLoaded extends CashierState {
  const CashierPaymentsLoaded(this.payments);

  final List<Payment> payments;

  @override
  List<Object?> get props => [payments];
}

final class CashierPaymentSummaryLoaded extends CashierState {
  const CashierPaymentSummaryLoaded(this.summaries);

  final List<PaymentSummary> summaries;

  @override
  List<Object?> get props => [summaries];
}

final class CashierSaleLoaded extends CashierState {
  const CashierSaleLoaded(this.sale);

  final Sale sale;

  @override
  List<Object?> get props => [sale];
}

final class CashierSaleItemsLoaded extends CashierState {
  const CashierSaleItemsLoaded(this.items);

  final List<SaleItem> items;

  @override
  List<Object?> get props => [items];
}

// ─── EXPORT ──────────────────────────────────

final class CashierExportSuccess extends CashierState {}

// ─── OUVERTURE / CLÔTURE ─────────────────────

final class CashierOpeningBalanceSet extends CashierState {}

final class CashierClosed extends CashierState {
  const CashierClosed(this.cashier);
  final Cashier cashier;

  @override
  List<Object?> get props => [cashier];
}

// ─── ERREUR ──────────────────────────────────

final class CashierError extends CashierState {
  const CashierError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
