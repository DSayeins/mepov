part of 'cart_bloc.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

final class CartInitial extends CartState {}

final class CartLoad extends CartState {}

final class CartProcess extends CartState {}

final class CartFail extends CartState {
  final String message;

  const CartFail(this.message);
}

final class CartSuccess extends CartState {}

final class CartProvideData extends CartState {
  final List<CartData> carts;

  const CartProvideData(this.carts);
}
