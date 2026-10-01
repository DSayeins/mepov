import 'package:equatable/equatable.dart';

/// Vente à crédit et son reste dû.
class OutstandingSale {
  const OutstandingSale(this.saleId, this.remaining);

  final String saleId;
  final int remaining;
}

/// Part d'un règlement affectée à une vente.
class PaymentAllocation extends Equatable {
  const PaymentAllocation({required this.saleId, required this.amount, required this.settles});

  final String saleId;
  final int amount;

  /// La vente est entièrement réglée après ce paiement.
  final bool settles;

  @override
  List<Object?> get props => [saleId, amount, settles];
}

/// Levée quand un règlement dépasse le total restant dû.
class OverpaymentException implements Exception {
  const OverpaymentException();
}

/// Répartit [amount] sur [sales] dans l'ordre donné (les plus anciennes d'abord).
/// Lève [OverpaymentException] si [amount] dépasse le total restant dû.
List<PaymentAllocation> allocatePayment(List<OutstandingSale> sales, int amount) {
  if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'doit être positif');
  final totalRemaining = sales.fold<int>(0, (sum, s) => sum + s.remaining);
  if (amount > totalRemaining) throw const OverpaymentException();

  final allocations = <PaymentAllocation>[];
  var left = amount;
  for (final sale in sales) {
    if (left == 0) break;
    if (sale.remaining <= 0) continue;
    final allocated = left < sale.remaining ? left : sale.remaining;
    allocations.add(PaymentAllocation(saleId: sale.saleId, amount: allocated, settles: allocated == sale.remaining));
    left -= allocated;
  }
  return allocations;
}
