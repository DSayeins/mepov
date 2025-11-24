part of 'payment_bloc.dart';

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object> get props => [];
}

final class PaymentInitial extends PaymentState {}

final class PaymentLoad extends PaymentState {}

final class PaymentSuccess extends PaymentState {}

final class PaymentProcess extends PaymentState {}

final class PaymentExposeCalcul extends PaymentState {
  final int paid;
  final int remain;

  const PaymentExposeCalcul(this.paid, this.remain);
}

final class PaymentFail extends PaymentState {
  final String message;

  const PaymentFail(this.message);
}

final class PaymentProvideData extends PaymentState {
  final List<Payment> payments;
  final TransactionHistory transaction;

  const PaymentProvideData(this.payments, this.transaction);
}
