part of 'expense_category_bloc.dart';

sealed class ExpenseCategoryState extends Equatable {
  const ExpenseCategoryState();
}

final class ExpenseCategoryInitial extends ExpenseCategoryState {
  @override
  List<Object?> get props => [];
}

final class ExpenseCategoryLoading extends ExpenseCategoryState {
  @override
  List<Object?> get props => [];
}

final class ExpenseCategoryLoaded extends ExpenseCategoryState {
  const ExpenseCategoryLoaded(this.categories);
  final List<ExpenseCategory> categories;
  @override
  List<Object?> get props => [categories];
}

final class ExpenseCategoryFailure extends ExpenseCategoryState {
  const ExpenseCategoryFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
