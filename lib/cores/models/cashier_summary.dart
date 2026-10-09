import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cashier_entry.dart';

/// Totaux de caisse sur une période (somme des journées affichées).
class CashierSummary extends Equatable {
  const CashierSummary({this.payment = 0, this.expense = 0, this.refund = 0, this.cashBalance = 0});

  factory CashierSummary.fromEntries(List<CashierEntry> entries) => entries.fold(
    const CashierSummary(),
    (sum, e) => CashierSummary(
      payment: sum.payment + e.payment,
      expense: sum.expense + e.expense,
      refund: sum.refund + e.refund,
      cashBalance: sum.cashBalance + e.cashBalance,
    ),
  );

  /// Montant encaissé, tous modes de paiement confondus.
  final int payment;

  /// Montant sorti (dépenses).
  final int expense;

  /// Montant remboursé.
  final int refund;

  /// Espèces attendues dans le tiroir sur la période.
  final int cashBalance;

  /// Solde net de la période.
  int get net => payment - expense - refund;

  @override
  List<Object> get props => [payment, expense, refund, cashBalance];
}
