part of 'cart_bloc.dart';

// ─────────────────────────────────────────────
//  CART EVENTS
// ─────────────────────────────────────────────

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object> get props => [];
}

/// Ajoute un article au panier
final class CartAdd extends CartEvent {
  final CartData cart;
  final int stockQuantity;

  const CartAdd(this.cart, this.stockQuantity);

  @override
  List<Object> get props => [cart, stockQuantity];
}

/// Vide le panier
final class CartEmpty extends CartEvent {
  const CartEmpty();
}

/// Met à jour un article du panier
final class CartUpdate extends CartEvent {
  final CartData cart;

  const CartUpdate(this.cart);

  @override
  List<Object> get props => [cart];
}

/// Supprime un article du panier
final class CartDelete extends CartEvent {
  final CartData cart;

  const CartDelete(this.cart);

  @override
  List<Object> get props => [cart];
}

/// Réinitialise le panier
final class CartReset extends CartEvent {
  const CartReset();
}
