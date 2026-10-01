part of 'cashier_bloc.dart';

sealed class CashierState extends Equatable {
  const CashierState();

  @override
  List<Object> get props => [];
}

final class CashierInitial extends CashierState {}

final class CashierLoading extends CashierState {}

final class CashierLoaded extends CashierState {
  const CashierLoaded(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object> get props => [entries];
}

final class CashierExporting extends CashierState {
  const CashierExporting(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object> get props => [entries];
}

final class CashierExported extends CashierState {
  const CashierExported(this.entries);

  final List<CashierEntry> entries;

  @override
  List<Object> get props => [entries];
}

final class CashierFailure extends CashierState {
  const CashierFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
