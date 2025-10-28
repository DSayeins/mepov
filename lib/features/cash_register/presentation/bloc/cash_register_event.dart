part of 'cash_register_bloc.dart';

@immutable
sealed class CashRegisterEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CashRegisterFetchListEvent extends CashRegisterEvent {}

final class CashRegisterAdd extends CashRegisterEvent {}

final class CashRegisterGetLastEvent extends CashRegisterEvent {}

final class CashRegisterExportExcel extends CashRegisterEvent {
  final DateTime? start;
  final DateTime? end;
  final bool maxDetail;

  CashRegisterExportExcel(this.start, this.end, this.maxDetail);

  @override
  List<Object?> get props => [start, end, maxDetail];
}

final class CashRegisterTotalCount extends CashRegisterEvent {}

final class CashRegisterGetSpendsAndPaymentsEvent extends CashRegisterEvent {
  final int cashRegisterId;

  CashRegisterGetSpendsAndPaymentsEvent(this.cashRegisterId);

  @override
  List<Object?> get props => [cashRegisterId];
}
