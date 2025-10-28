part of 'cart_bloc.dart';

@immutable
sealed class CartEvent {}

final class CartAddItemEvent extends CartEvent {
  final Cart cart;

  CartAddItemEvent(this.cart);
}

final class CartEmptyEvent extends CartEvent {}

final class CartRemoveEvent extends CartEvent {
  final int id;

  CartRemoveEvent(this.id);
}

final class CartUpdateEvent extends CartEvent {
  final Cart cart;

  CartUpdateEvent(this.cart);
}

final class CartGetAllByPaymentEvent extends CartEvent {
  final int paymentID;

  CartGetAllByPaymentEvent(this.paymentID);
}
