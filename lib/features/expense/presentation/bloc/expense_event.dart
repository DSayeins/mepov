part of 'expense_bloc.dart';

sealed class ExpenseEvent extends Equatable {
  const ExpenseEvent();
  @override
  List<Object> get props => [];
}

final class LoadExpensesRequested extends ExpenseEvent {
  const LoadExpensesRequested();
}

final class CreateExpenseRequested extends ExpenseEvent {
  const CreateExpenseRequested(this.expense);
  final Expense expense;
  @override
  List<Object> get props => [expense];
}

final class UpdateExpenseRequested extends ExpenseEvent {
  const UpdateExpenseRequested(this.expense);
  final Expense expense;
  @override
  List<Object> get props => [expense];
}

final class DeleteExpenseRequested extends ExpenseEvent {
  const DeleteExpenseRequested(this.id);
  final String id;
  @override
  List<Object> get props => [id];
}

final class ExportExpensesRequested extends ExpenseEvent {
  const ExportExpensesRequested(this.expenses);
  final List<Expense> expenses;
  @override
  List<Object> get props => [expenses];
}

final class ExportExpenseCategorySummaryRequested extends ExpenseEvent {
  const ExportExpenseCategorySummaryRequested(this.expenses);
  final List<Expense> expenses;
  @override
  List<Object> get props => [expenses];
}
