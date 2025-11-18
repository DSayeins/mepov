part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

final class PaymentInit extends PaymentEvent {
  final int transactionId;

  const PaymentInit(this.transactionId);
}

final class PaymentCalculate extends PaymentEvent {
  final List<Payment> payments;
  final int net;

  const PaymentCalculate(this.payments, this.net);
}

final class PaymentStore extends PaymentEvent {
  final Map<String, dynamic> data;

  const PaymentStore(this.data);
}
