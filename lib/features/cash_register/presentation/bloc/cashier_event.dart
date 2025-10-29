part of 'cashier_bloc.dart';

sealed class CashierEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CashierFetchListEvent extends CashierEvent {}

final class CashierAdd extends CashierEvent {}

final class CashierGetLastEvent extends CashierEvent {}

final class CashierExportExcel extends CashierEvent {
  final DateTime? start;
  final DateTime? end;
  final bool maxDetail;

  CashierExportExcel(this.start, this.end, this.maxDetail);

  @override
  List<Object?> get props => [start, end, maxDetail];
}

final class CashierTotalCount extends CashierEvent {}

final class CashierGetSpendsAndPaymentsEvent extends CashierEvent {
  final int cashRegisterId;

  CashierGetSpendsAndPaymentsEvent(this.cashRegisterId);

  @override
  List<Object?> get props => [cashRegisterId];
}

final class CashierGetSpent extends CashierEvent {
  final int cashRegisterId;

  CashierGetSpent(this.cashRegisterId);
}
