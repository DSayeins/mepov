part of 'cash_register_history__bloc.dart';

@immutable
sealed class CashRegisterHistoryState {}

final class CashRegisterHistoryInitial extends CashRegisterHistoryState {}

final class CashRegisterHistoryTotal extends CashRegisterHistoryState {
  final int amount;
  final int spent;

  CashRegisterHistoryTotal(this.amount, this.spent);
}
