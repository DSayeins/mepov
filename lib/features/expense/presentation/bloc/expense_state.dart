part of 'expense_bloc.dart';

sealed class ExpenseState extends Equatable {
  const ExpenseState();
  @override
  List<Object> get props => [];
}

final class ExpenseInitial extends ExpenseState {}

final class ExpenseLoading extends ExpenseState {}

final class ExpenseLoaded extends ExpenseState {
  const ExpenseLoaded(this.expenses);
  final List<Expense> expenses;
  @override
  List<Object> get props => [expenses];
}

final class ExpenseFailure extends ExpenseState {
  const ExpenseFailure(this.message);
  final String message;
  @override
  List<Object> get props => [message];
}

final class ExpenseExporting extends ExpenseState {
  const ExpenseExporting(this.expenses);
  final List<Expense> expenses;
  @override
  List<Object> get props => [expenses];
}

final class ExpenseExported extends ExpenseState {
  const ExpenseExported(this.expenses);
  final List<Expense> expenses;
  @override
  List<Object> get props => [expenses];
}
