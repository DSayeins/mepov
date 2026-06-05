import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/dtos/expense_dto.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/usecases/create_expense.dart';
import 'package:mepov/features/expense/domain/usecases/delete_expense.dart';
import 'package:mepov/features/expense/domain/usecases/get_expenses.dart';
import 'package:mepov/features/expense/domain/usecases/update_expense.dart';

part 'expense_event.dart';
part 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  ExpenseBloc({
    required GetExpenses getExpenses,
    required CreateExpense createExpense,
    required UpdateExpense updateExpense,
    required DeleteExpense deleteExpense,
  })  : _getExpenses   = getExpenses,
        _createExpense = createExpense,
        _updateExpense = updateExpense,
        _deleteExpense = deleteExpense,
        super(ExpenseInitial()) {
    on<LoadExpensesRequested>(_onLoad);
    on<CreateExpenseRequested>(_onCreate);
    on<UpdateExpenseRequested>(_onUpdate);
    on<DeleteExpenseRequested>(_onDelete);
  }

  final GetExpenses   _getExpenses;
  final CreateExpense _createExpense;
  final UpdateExpense _updateExpense;
  final DeleteExpense _deleteExpense;

  Future<void> _onLoad(LoadExpensesRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _getExpenses();
    result.fold(
      (failure)  => emit(ExpenseFailure(failure.message)),
      (expenses) => emit(ExpenseLoaded(expenses)),
    );
  }

  Future<void> _onCreate(CreateExpenseRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _createExpense(event.dto);
    result.fold(
      (failure) => emit(ExpenseFailure(failure.message)),
      (_)        => add(const LoadExpensesRequested()),
    );
  }

  Future<void> _onUpdate(UpdateExpenseRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _updateExpense(event.id, event.dto);
    result.fold(
      (failure) => emit(ExpenseFailure(failure.message)),
      (_)        => add(const LoadExpensesRequested()),
    );
  }

  Future<void> _onDelete(DeleteExpenseRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _deleteExpense(event.id);
    result.fold(
      (failure) => emit(ExpenseFailure(failure.message)),
      (_)        => add(const LoadExpensesRequested()),
    );
  }
}
