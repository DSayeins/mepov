part of 'expense_bloc.dart';

sealed class ExpenseState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ExpenseInitial extends ExpenseState {}

final class ExpenseDisplayList extends ExpenseState {
  final List<Expense> expenses;

  ExpenseDisplayList(this.expenses);
}

final class ExpenseLoaded extends ExpenseState {}

final class ExpenseCatchException extends ExpenseState {
  final String message;

  ExpenseCatchException(this.message);
}

final class ExpenseSearchState extends ExpenseState {
  final List<Expense> expenses;

  ExpenseSearchState(this.expenses);

  @override
  List<Object?> get props => [expenses];
}
