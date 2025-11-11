part of 'expense_bloc.dart';

sealed class ExpenseState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ExpenseInitial extends ExpenseState {}

final class ExpenseProvideData extends ExpenseState {
  final List<Expense> expenses;

  ExpenseProvideData(this.expenses);
}

final class ExpenseLoad extends ExpenseState {}

final class ExpenseSuccess extends ExpenseState {}

final class ExpenseDeleted extends ExpenseState {}

final class ExpenseProcess extends ExpenseState {}

final class ExpenseFail extends ExpenseState {
  final String message;

  ExpenseFail(this.message);
}

final class ExpenseSearchState extends ExpenseState {
  final List<Expense> expenses;

  ExpenseSearchState(this.expenses);

  @override
  List<Object?> get props => [expenses];
}
