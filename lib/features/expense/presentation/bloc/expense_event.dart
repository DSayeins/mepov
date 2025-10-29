part of 'expense_bloc.dart';

sealed class ExpenseEvent {}

final class ExpenseGetAllEvent extends ExpenseEvent {}

final class ExpenseAddEvent extends ExpenseEvent {
  final Expense expense;

  ExpenseAddEvent(this.expense);
}

final class ExpenseDeleteEvent extends ExpenseEvent {
  final int id;

  ExpenseDeleteEvent(this.id);
}

final class ExpenseExportEvent extends ExpenseEvent {}

final class ExpenseGetAllByCasherEvent extends ExpenseEvent {
  final int id;

  ExpenseGetAllByCasherEvent(this.id);
}

final class ExpenseSearchEvent extends ExpenseEvent {
  final String value;

  ExpenseSearchEvent(this.value);
}
