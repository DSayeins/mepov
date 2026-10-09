import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';

class CashierEntry extends Equatable {
  const CashierEntry({
    required this.id,
    required this.createdAt,
    this.paymentsByMethod = const {},
    this.expense = 0,
    this.refund = 0,
    this.cashExpense = 0,
    this.cashRefund = 0,
    this.reference,
    this.saleItems = const [],
    this.expenseItems = const [],
    this.refundItems = const [],
  });

  final String id;
  final DateTime createdAt;

  /// Montants encaissés (vente directe ou règlement crédit), par mode de paiement.
  final Map<PaymentMethod, int> paymentsByMethod;

  /// Montant encaissé, tous modes de paiement confondus.
  int get payment => paymentsByMethod.values.fold(0, (sum, v) => sum + v);

  /// Montant sorti (dépense).
  final int expense;

  /// Montant remboursé.
  final int refund;

  /// Part des dépenses payée en espèces.
  final int cashExpense;

  /// Part des remboursements payée en espèces.
  final int cashRefund;

  /// Identifiant de l'entité source (sale, expense…).
  final String? reference;

  /// Ventes et crédits du jour.
  final List<Sale> saleItems;

  /// Dépenses du jour.
  final List<Expense> expenseItems;

  /// Remboursements du jour (ventes de type refund).
  final List<Sale> refundItems;

  /// Solde net de cette entrée.
  int get net => payment - expense - refund;

  /// Espèces attendues dans le tiroir : encaissements en espèces moins
  /// dépenses et remboursements payés en espèces.
  int get cashBalance => (paymentsByMethod[PaymentMethod.cash] ?? 0) - cashExpense - cashRefund;

  @override
  List<Object?> get props => [
    id, createdAt, paymentsByMethod, expense, refund, cashExpense, cashRefund, reference, saleItems, expenseItems,
    refundItems,
  ];
}
