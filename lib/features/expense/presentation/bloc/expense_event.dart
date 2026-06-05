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
  const CreateExpenseRequested(this.dto);
  final ExpenseDto dto;
  @override
  List<Object> get props => [dto];
}

final class UpdateExpenseRequested extends ExpenseEvent {
  const UpdateExpenseRequested(this.id, this.dto);
  final int id;
  final ExpenseDto dto;
  @override
  List<Object> get props => [id, dto];
}

final class DeleteExpenseRequested extends ExpenseEvent {
  const DeleteExpenseRequested(this.id);
  final int id;
  @override
  List<Object> get props => [id];
}
