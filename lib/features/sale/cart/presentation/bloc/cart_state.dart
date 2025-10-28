part of 'cart_bloc.dart';

@immutable
sealed class CartState {}

final class CartInitial extends CartState {}

final class CartError extends CartState {
  final String message;

  CartError(this.message);
}

final class CartUpdated extends CartState {
  final List<Cart> carts;

  CartUpdated(this.carts);
}

final class CartLoaded extends CartState {}

final class CartListFetched extends CartState {
  final List<Cart> carts;
  final int total;

  CartListFetched(this.carts, this.total);
}
