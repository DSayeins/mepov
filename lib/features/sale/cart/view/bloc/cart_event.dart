part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object> get props => [];
}

final class CartAdd extends CartEvent {
  final CartData cart;

  const CartAdd(this.cart);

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
