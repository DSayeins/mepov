part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object> get props => [];
}

final class CartAdd extends CartEvent {
  final CartData cart;
  final int stockQuantity;

  const CartAdd(this.cart, this.stockQuantity);

  @override
  List<Object> get props => [cart];
}

final class CartEmpty extends CartEvent {}

final class CartUpdate extends CartEvent {
  final CartData cart;

  const CartUpdate(this.cart);
}

final class CartDelete extends CartEvent {
  final CartData cart;

  const CartDelete(this.cart);
}
