part of 'expense_category_bloc.dart';

sealed class ExpenseCategoryEvent extends Equatable {
  const ExpenseCategoryEvent();
}

final class LoadExpenseCategoriesRequested extends ExpenseCategoryEvent {
  const LoadExpenseCategoriesRequested();
  @override
  List<Object?> get props => [];
}

final class CreateExpenseCategoryRequested extends ExpenseCategoryEvent {
  const CreateExpenseCategoryRequested(this.category);
  final ExpenseCategory category;
  @override
  List<Object?> get props => [category];
}

final class UpdateExpenseCategoryRequested extends ExpenseCategoryEvent {
  const UpdateExpenseCategoryRequested(this.category);
  final ExpenseCategory category;
  @override
  List<Object?> get props => [category];
}

final class DeleteExpenseCategoryRequested extends ExpenseCategoryEvent {
  const DeleteExpenseCategoryRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}
