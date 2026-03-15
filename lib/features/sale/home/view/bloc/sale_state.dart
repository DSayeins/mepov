part of 'sale_bloc.dart';

// ─────────────────────────────────────────────
//  SALE STATES
// ─────────────────────────────────────────────

sealed class SaleState extends Equatable {
  const SaleState();

  @override
  List<Object> get props => [];
}

/// État initial
final class SaleInitial extends SaleState {
  const SaleInitial();
}

/// Calcul en cours
final class SaleCalculating extends SaleState {
  const SaleCalculating();
}

/// Traitement en cours
final class SaleProcessing extends SaleState {
  const SaleProcessing();
}

/// Panier calculé avec succès
final class SaleCalculated extends SaleState {
  final int totalAmount;
  final int discount;
  final int net;

  const SaleCalculated({
    required this.totalAmount,
    required this.discount,
    required this.net,
  });

  @override
  List<Object> get props => [totalAmount, discount, net];
}

/// Vente/remboursement terminé avec succès
final class SaleCompleted extends SaleState {
  const SaleCompleted();
}

/// Erreur survenue
final class SaleError extends SaleState {
  final String message;

  const SaleError(this.message);

  @override
  List<Object> get props => [message];
}
