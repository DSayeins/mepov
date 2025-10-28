part of 'cash_register_history__bloc.dart';

@immutable
sealed class CashRegisterHistoryEvent {}

final class CashRegisterHistoryTotalEvent extends CashRegisterHistoryEvent {}
