part of 'payment_bloc.dart';

@immutable
sealed class PaymentEvent {}

final class CalculateAmount extends PaymentEvent {
  final List<Cart> carts;

  CalculateAmount(this.carts);
}

final class SavePayment extends PaymentEvent {}

final class PaymentFetchAll extends PaymentEvent {
  final int cashRegisterID;

  PaymentFetchAll(this.cashRegisterID);
}
