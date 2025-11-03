part of 'payment_bloc.dart';

@immutable
sealed class PaymentState {}

final class PaymentInitial extends PaymentState {}

final class PaymentUpdated extends PaymentState {
  final int amount;

  PaymentUpdated(this.amount);
}

final class PaymentFail extends PaymentState {
  final String message;

  PaymentFail(this.message);
}

final class PaymentProcess extends PaymentState {}

final class PaymentSuccess extends PaymentState {}

final class PaymentProvideData extends PaymentState {
  final List<Payment> payments;

  PaymentProvideData(this.payments);
}

final class PaymentLoad extends PaymentState {}
