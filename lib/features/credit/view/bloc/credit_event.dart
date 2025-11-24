part of 'credit_bloc.dart';

sealed class CreditEvent extends Equatable {
  const CreditEvent();

  @override
  List<Object> get props => [];
}

final class CreditInit extends CreditEvent {}

final class CreditExportExcel extends CreditEvent {
  final List<CreditData> credits;

  const CreditExportExcel(this.credits);
}

final class CreditPaymentExportExcel extends CreditEvent {
  final List<Payment> payments;
  final CreditData credit;

  const CreditPaymentExportExcel({required this.payments, required this.credit});
}

final class CreditGetPayments extends CreditEvent {
  final int creditId;

  const CreditGetPayments(this.creditId);
}

final class CreditStorePayment extends CreditEvent {
  final Map<String, dynamic> data;

  const CreditStorePayment(this.data);
}
