part of 'payment_bloc.dart';

// ─────────────────────────────────────────────
//  PAYMENT EVENTS
// ─────────────────────────────────────────────

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

/// Initialise les paiements d'une vente
final class PaymentInit extends PaymentEvent {
  final int saleId;

  const PaymentInit(this.saleId);

  @override
  List<Object> get props => [saleId];
}

/// Calcule les totaux payés et restants
final class PaymentCalculate extends PaymentEvent {
  final List<Payment> payments;
  final int total;

  const PaymentCalculate(this.payments, this.total);

  @override
  List<Object> get props => [payments, total];
}

/// Ajoute un nouveau paiement
final class PaymentAdd extends PaymentEvent {
  final Payment payment;

  const PaymentAdd(this.payment);

  @override
  List<Object> get props => [payment];
}

/// Supprime un paiement
final class PaymentRemove extends PaymentEvent {
  final Payment payment;

  const PaymentRemove(this.payment);

  @override
  List<Object> get props => [payment];
}

/// Valide la transaction (vente)
final class PaymentValidate extends PaymentEvent {
  final int saleId;

  const PaymentValidate(this.saleId);

  @override
  List<Object> get props => [saleId];
}
