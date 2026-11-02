import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cashier_entry.dart';

/// Caisse en cours : totaux des opérations depuis le début de la période (dernière clôture ou mise en service).
class CurrentRegister extends Equatable {
  const CurrentRegister({required this.start, required this.entry});

  final DateTime start;
  final CashierEntry entry;

  /// Vrai si rien ne s'est passé depuis le début de la période (ni paiement, vente, dépense ni remboursement).
  bool get isEmpty =>
      entry.paymentsByMethod.isEmpty &&
      entry.saleItems.isEmpty &&
      entry.expenseItems.isEmpty &&
      entry.refundItems.isEmpty;

  @override
  List<Object?> get props => [start, entry];
}
