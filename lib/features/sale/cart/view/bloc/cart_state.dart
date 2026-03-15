part of 'cart_bloc.dart';

// ─────────────────────────────────────────────
//  CART STATES
// ─────────────────────────────────────────────

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

/// État initial
final class CartInitial extends CartState {
  const CartInitial();
}

/// Traitement en cours
final class CartProcessing extends CartState {
  const CartProcessing();
}

/// Panier mis à jour avec succès
final class CartUpdated extends CartState {
  final List<CartData> carts;

  const CartUpdated({required this.carts});

  @override
  List<Object> get props => [carts];
}

/// Panier vidé avec succès
final class CartEmptied extends CartState {
  const CartEmptied();
}

/// Erreur survenue
final class CartError extends CartState {
  final String message;

  const CartError(this.message);

  @override
  List<Object> get props => [message];
}
