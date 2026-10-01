part of 'cashier_bloc.dart';

sealed class CashierEvent extends Equatable {
  const CashierEvent();

  @override
  List<Object> get props => [];
}

final class LoadCashierRequested extends CashierEvent {
  const LoadCashierRequested();
}

final class ExportCashierRequested extends CashierEvent {
  const ExportCashierRequested(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object> get props => [entries];
}
