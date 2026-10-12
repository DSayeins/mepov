import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/expense/domain/usecases/create_expense.dart';
import 'package:mepov/features/expense/domain/usecases/delete_expense.dart';
import 'package:mepov/features/expense_category/domain/usecases/export_expense_category_summary.dart';
import 'package:mepov/features/expense/domain/usecases/export_expenses.dart';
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
    required ExportExpenses exportExpenses,
    required ExportExpenseCategorySummary exportCategorySummary,
    required ActivityLogService activityLogService,
  }) : _getExpenses = getExpenses,
       _activityLogService = activityLogService,
       _createExpense = createExpense,
       _updateExpense = updateExpense,
       _deleteExpense = deleteExpense,
       _exportExpenses = exportExpenses,
       _exportCategorySummary = exportCategorySummary,
       super(ExpenseInitial()) {
    on<LoadExpensesRequested>(_onLoad);
    on<CreateExpenseRequested>(_onCreate);
    on<UpdateExpenseRequested>(_onUpdate);
    on<DeleteExpenseRequested>(_onDelete);
    on<ExportExpensesRequested>(_onExport);
    on<ExportExpenseCategorySummaryRequested>(_onExportCategorySummary);
  }

  final GetExpenses _getExpenses;
  final CreateExpense _createExpense;
  final UpdateExpense _updateExpense;
  final DeleteExpense _deleteExpense;
  final ExportExpenses _exportExpenses;
  final ExportExpenseCategorySummary _exportCategorySummary;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadExpensesRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _getExpenses();
    result.fold((failure) => emit(ExpenseFailure(failure.message)), (expenses) => emit(ExpenseLoaded(expenses)));
  }

  Future<void> _onCreate(CreateExpenseRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _createExpense(event.expense);
    result.fold((failure) => emit(ExpenseFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.expenseCreated, details: _describe(event.expense));
      add(const LoadExpensesRequested());
    });
  }

  Future<void> _onUpdate(UpdateExpenseRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await _updateExpense(event.expense);
    result.fold((failure) => emit(ExpenseFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.expenseUpdated, details: _describe(event.expense));
      add(const LoadExpensesRequested());
    });
  }

  Future<void> _onDelete(DeleteExpenseRequested event, Emitter<ExpenseState> emit) async {
    // Dépense relevée avant la suppression, pour le journal.
    final current = state;
    final deleted = current is ExpenseLoaded ? current.expenses.where((e) => e.id == event.id).firstOrNull : null;

    emit(ExpenseLoading());
    final result = await _deleteExpense(event.id);
    result.fold((failure) => emit(ExpenseFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.expenseDeleted, details: deleted == null ? null : _describe(deleted));
      add(const LoadExpensesRequested());
    });
  }

  /// « Transport · 2 000 · Wave » pour le journal.
  static String _describe(Expense e) =>
      '${e.category} · ${Convert.numberToDisplay(e.amount)} · ${e.paymentMethod.label}';

  Future<void> _onExport(ExportExpensesRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseExporting(event.expenses));
    final result = await _exportExpenses(event.expenses);
    result.fold((failure) => emit(ExpenseFailure(failure.message)), (_) => emit(ExpenseExported(event.expenses)));
  }

  Future<void> _onExportCategorySummary(ExportExpenseCategorySummaryRequested event, Emitter<ExpenseState> emit) async {
    emit(ExpenseExporting(event.expenses));
    final result = await _exportCategorySummary(event.expenses);
    result.fold((failure) => emit(ExpenseFailure(failure.message)), (_) => emit(ExpenseExported(event.expenses)));
  }
}
