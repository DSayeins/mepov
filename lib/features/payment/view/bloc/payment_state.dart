part of 'payment_bloc.dart';

// ─────────────────────────────────────────────
//  PAYMENT STATES
// ─────────────────────────────────────────────

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object> get props => [];
}

/// État initial
final class PaymentInitial extends PaymentState {
  const PaymentInitial();
}

/// Chargement en cours
final class PaymentLoading extends PaymentState {
  const PaymentLoading();
}

/// Traitement en cours
final class PaymentProcessing extends PaymentState {
  const PaymentProcessing();
}

/// Données chargées avec succès
final class PaymentLoaded extends PaymentState {
  final List<Payment> payments;
  final TransactionHistory transaction;

  const PaymentLoaded({required this.payments, required this.transaction});

  @override
  List<Object> get props => [payments, transaction];
}

/// Calcul mis à jour
final class PaymentCalculUpdated extends PaymentState {
  final int paid;
  final int remain;

  const PaymentCalculUpdated({required this.paid, required this.remain});

  @override
  List<Object> get props => [paid, remain];
}

/// Paiement ajouté avec succès
final class PaymentAdded extends PaymentState {
  const PaymentAdded();
}

/// Paiement supprimé avec succès
final class PaymentRemoved extends PaymentState {
  const PaymentRemoved();
}

/// Transaction validée avec succès
final class PaymentValidated extends PaymentState {
  const PaymentValidated();
}

/// Erreur survenue
final class PaymentError extends PaymentState {
  final String message;

  const PaymentError(this.message);

  @override
  List<Object> get props => [message];
}
