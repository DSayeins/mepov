import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/create_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/delete_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/get_expense_categories.dart';
import 'package:mepov/features/expense_category/domain/usecases/update_expense_category.dart';

part 'expense_category_event.dart';
part 'expense_category_state.dart';

class ExpenseCategoryBloc extends Bloc<ExpenseCategoryEvent, ExpenseCategoryState> {
  ExpenseCategoryBloc({
    required GetExpenseCategories getExpenseCategories,
    required CreateExpenseCategory createExpenseCategory,
    required UpdateExpenseCategory updateExpenseCategory,
    required DeleteExpenseCategory deleteExpenseCategory,
  }) : _getAll = getExpenseCategories,
       _create = createExpenseCategory,
       _update = updateExpenseCategory,
       _delete = deleteExpenseCategory,
       super(ExpenseCategoryInitial()) {
    on<LoadExpenseCategoriesRequested>(_onLoad);
    on<CreateExpenseCategoryRequested>(_onCreate);
    on<UpdateExpenseCategoryRequested>(_onUpdate);
    on<DeleteExpenseCategoryRequested>(_onDelete);
  }

  final GetExpenseCategories _getAll;
  final CreateExpenseCategory _create;
  final UpdateExpenseCategory _update;
  final DeleteExpenseCategory _delete;

  Future<void> _onLoad(LoadExpenseCategoriesRequested event, Emitter<ExpenseCategoryState> emit) async {
    emit(ExpenseCategoryLoading());
    final result = await _getAll();
    result.fold(
      (failure) => emit(ExpenseCategoryFailure(failure.message)),
      (categories) => emit(ExpenseCategoryLoaded(categories)),
    );
  }

  Future<void> _onCreate(CreateExpenseCategoryRequested event, Emitter<ExpenseCategoryState> emit) async {
    emit(ExpenseCategoryLoading());
    final result = await _create(event.category);
    result.fold(
      (failure) => emit(ExpenseCategoryFailure(failure.message)),
      (_) => add(const LoadExpenseCategoriesRequested()),
    );
  }

  Future<void> _onUpdate(UpdateExpenseCategoryRequested event, Emitter<ExpenseCategoryState> emit) async {
    emit(ExpenseCategoryLoading());
    final result = await _update(event.category);
    result.fold(
      (failure) => emit(ExpenseCategoryFailure(failure.message)),
      (_) => add(const LoadExpenseCategoriesRequested()),
    );
  }

  Future<void> _onDelete(DeleteExpenseCategoryRequested event, Emitter<ExpenseCategoryState> emit) async {
    emit(ExpenseCategoryLoading());
    final result = await _delete(event.id);
    result.fold(
      (failure) => emit(ExpenseCategoryFailure(failure.message)),
      (_) => add(const LoadExpenseCategoriesRequested()),
    );
  }
}
