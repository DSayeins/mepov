part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object> get props => [];
}

final class CartLoaded extends CartEvent {
  const CartLoaded();
}

final class AddToCartRequested extends CartEvent {
  const AddToCartRequested(this.dto);

  final SaleItem dto;

  @override
  List<Object> get props => [dto];
}

final class RemoveFromCartRequested extends CartEvent {
  const RemoveFromCartRequested(this.productId);

  final String productId;

  @override
  List<Object> get props => [productId];
}

final class CartQuantityUpdated extends CartEvent {
  const CartQuantityUpdated({required this.productId, required this.quantity});

  final String productId;
  final int quantity;

  @override
  List<Object> get props => [productId, quantity];
}

final class CartReductionUpdated extends CartEvent {
  const CartReductionUpdated({required this.productId, required this.reduction});

  final String productId;
  final int reduction;

  @override
  List<Object> get props => [productId, reduction];
}

/// Remise globale de la vente (montant), remise à zéro quand le panier est vidé.
final class CartDiscountUpdated extends CartEvent {
  const CartDiscountUpdated(this.discount);

  final int discount;

  @override
  List<Object> get props => [discount];
}

final class CartCleared extends CartEvent {
  const CartCleared();
}
