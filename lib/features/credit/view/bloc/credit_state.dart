part of 'credit_bloc.dart';

sealed class CreditState extends Equatable {
  const CreditState();

  @override
  List<Object> get props => [];
}

final class CreditInitial extends CreditState {}

final class CreditProvideData extends CreditState {
  final List<CreditData> credits;

  const CreditProvideData({required this.credits});
}

final class CreditProvidePayments extends CreditState {
  final List<Payment> payments;
  final CreditData credit;

  const CreditProvidePayments({required this.payments, required this.credit});
}

final class CreditLoad extends CreditState {}

final class CreditLoadPayment extends CreditState {}

final class CreditFail extends CreditState {
  final String message;

  const CreditFail({required this.message});
}

final class CreditSuccess extends CreditState {}

final class CreditProcess extends CreditState {}

final class CreditDeleteSuccess extends CreditState {}

final class CreditExportSuccess extends CreditState {}

final class CreditExportPaymentSuccess extends CreditState {}
