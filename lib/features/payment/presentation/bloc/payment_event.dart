part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

final class CreatePaymentRequested extends PaymentEvent {
  const CreatePaymentRequested(this.payment);

  final Payment payment;

  @override
  List<Object> get props => [payment];
}

final class CreatePaymentsRequested extends PaymentEvent {
  const CreatePaymentsRequested(this.payments);

  final List<Payment> payments;

  @override
  List<Object> get props => [payments];
}
