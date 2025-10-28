part of 'cash_register_bloc.dart';

@immutable
sealed class CashRegisterState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CashRegisterInitial extends CashRegisterState {}

final class CashRegisterUpdated extends CashRegisterState {
  final List<CashRegister> cashRegisters;
  final Map<String, dynamic> map;

  CashRegisterUpdated(this.cashRegisters, this.map);
}

final class CashRegisterError extends CashRegisterState {
  final String message;

  CashRegisterError(this.message);
}

final class CashRegisterLoad extends CashRegisterState {}

final class CashRegisterFetchLast extends CashRegisterState {
  final CashRegister last;

  CashRegisterFetchLast(this.last);
}

final class CashRegisterTotalDisplay extends CashRegisterState {
  final int total;
  final int spent;

  CashRegisterTotalDisplay(this.total, this.spent);
}

final class CashRegisterSuccess extends CashRegisterState {
  final String message;

  CashRegisterSuccess(this.message);
}

final class CashRegisterGetSpendsAndPaymentState extends CashRegisterState {
  final List<Spent> spends;
  final List<Payment> payments;

  CashRegisterGetSpendsAndPaymentState({required this.spends, required this.payments});

  @override
  List<Object?> get props => [spends, payments];
}
