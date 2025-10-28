part of 'payment_bloc.dart';

@immutable
sealed class PaymentState {}

final class PaymentInitial extends PaymentState {}

final class PaymentUpdated extends PaymentState {
  final int amount;

  PaymentUpdated(this.amount);
}

final class PaymentExceptionCatched extends PaymentState {
  final String message;

  PaymentExceptionCatched(this.message);
}

final class PaymentProcessing extends PaymentState {
  final bool state;

  PaymentProcessing(this.state);
}

final class PaymentDisplayList extends PaymentState {
  final List<Payment> payments;

  PaymentDisplayList(this.payments);
}

final class PaymentLoad extends PaymentState {}

final class PaymentNotifier extends PaymentState {}
