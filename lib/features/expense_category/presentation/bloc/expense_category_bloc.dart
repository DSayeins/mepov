import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/create_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/delete_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/get_expense_categories.dart';
import 'package:mepov/features/expense_category/domain/usecases/update_expense_category.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'expense_category_event.dart';
part 'expense_category_state.dart';

class ExpenseCategoryBloc extends Bloc<ExpenseCategoryEvent, ExpenseCategoryState> {
  ExpenseCategoryBloc({
    required GetExpenseCategories getExpenseCategories,
    required CreateExpenseCategory createExpenseCategory,
    required UpdateExpenseCategory updateExpenseCategory,
    required DeleteExpenseCategory deleteExpenseCategory,
    required ActivityLogService activityLogService,
  }) : _getAll = getExpenseCategories,
       _activityLogService = activityLogService,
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
  final ActivityLogService _activityLogService;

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
    result.fold((failure) => emit(ExpenseCategoryFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.expenseCategoryCreated, details: event.category.name);
      add(const LoadExpenseCategoriesRequested());
    });
  }

  Future<void> _onUpdate(UpdateExpenseCategoryRequested event, Emitter<ExpenseCategoryState> emit) async {
    emit(ExpenseCategoryLoading());
    final result = await _update(event.category);
    result.fold((failure) => emit(ExpenseCategoryFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.expenseCategoryUpdated, details: event.category.name);
      add(const LoadExpenseCategoriesRequested());
    });
  }

  Future<void> _onDelete(DeleteExpenseCategoryRequested event, Emitter<ExpenseCategoryState> emit) async {
    // Nom relevé avant la suppression, pour le journal.
    final current = state;
    final name = current is ExpenseCategoryLoaded
        ? current.categories.where((c) => c.id == event.id).firstOrNull?.name
        : null;

    emit(ExpenseCategoryLoading());
    final result = await _delete(event.id);
    result.fold((failure) => emit(ExpenseCategoryFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.expenseCategoryDeleted, details: name);
      add(const LoadExpenseCategoriesRequested());
    });
  }
}
