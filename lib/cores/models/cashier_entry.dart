import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/sale.dart';

class CashierEntry extends Equatable {
  const CashierEntry({
    required this.id,
    required this.createdAt,
    this.payment = 0,
    this.expense = 0,
    this.refund = 0,
    this.reference,
    this.saleItems = const [],
    this.expenseItems = const [],
    this.refundItems = const [],
  });

  final String id;
  final DateTime createdAt;

  /// Montant encaissé (vente directe ou règlement crédit).
  final int payment;

  /// Montant sorti (dépense).
  final int expense;

  /// Montant remboursé.
  final int refund;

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

  @override
  List<Object?> get props => [id, createdAt, payment, expense, refund, reference, saleItems, expenseItems, refundItems];
}
