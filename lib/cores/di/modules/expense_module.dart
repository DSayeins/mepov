import 'package:get_it/get_it.dart';
import 'package:mepov/features/expense_category/data/datasource/expense_category_local_datasource.dart';
import 'package:mepov/features/expense/data/datasource/expense_local_datasource.dart';
import 'package:mepov/features/expense_category/data/repository/expense_category_repository_impl.dart';
import 'package:mepov/features/expense/data/repository/expense_repository_impl.dart';
import 'package:mepov/features/expense_category/domain/repository/expense_category_repository.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';
import 'package:mepov/features/expense/data/service/expense_export_service.dart';
import 'package:mepov/features/expense/domain/usecases/create_expense.dart';
import 'package:mepov/features/expense_category/domain/usecases/create_expense_category.dart';
import 'package:mepov/features/expense/domain/usecases/delete_expense.dart';
import 'package:mepov/features/expense_category/domain/usecases/delete_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/export_expense_category_summary.dart';
import 'package:mepov/features/expense/domain/usecases/export_expenses.dart';
import 'package:mepov/features/expense_category/domain/usecases/get_expense_categories.dart';
import 'package:mepov/features/expense/domain/usecases/get_expenses.dart';
import 'package:mepov/features/expense/domain/usecases/update_expense.dart';
import 'package:mepov/features/expense_category/domain/usecases/update_expense_category.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerExpense(GetIt sl, Database db) {
  sl.registerLazySingleton<ExpenseLocalDatasource>(() => ExpenseLocalDatasource(db));
  sl.registerLazySingleton<ExpenseCategoryLocalDatasource>(() => ExpenseCategoryLocalDatasource(db));

  sl.registerLazySingleton<ExpenseExportService>(() => const ExpenseExportService());

  sl.registerLazySingleton<ExpenseRepository>(() => ExpenseRepositoryImpl(localDatasource: sl(), exportService: sl()));
  sl.registerLazySingleton<ExpenseCategoryRepository>(() => ExpenseCategoryRepositoryImpl(sl()));

  sl.registerLazySingleton(() => GetExpenses(sl()));
  sl.registerLazySingleton(() => CreateExpense(sl()));
  sl.registerLazySingleton(() => UpdateExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));
  sl.registerLazySingleton(() => ExportExpenses(sl()));
  sl.registerLazySingleton(() => ExportExpenseCategorySummary(sl()));

  sl.registerLazySingleton(() => GetExpenseCategories(sl()));
  sl.registerLazySingleton(() => CreateExpenseCategory(sl()));
  sl.registerLazySingleton(() => UpdateExpenseCategory(sl()));
  sl.registerLazySingleton(() => DeleteExpenseCategory(sl()));

  sl.registerFactory(
    () => ExpenseBloc(
      getExpenses: sl(),
      createExpense: sl(),
      updateExpense: sl(),
      deleteExpense: sl(),
      exportExpenses: sl(),
      exportCategorySummary: sl(),
    ),
  );

  sl.registerFactory(
    () => ExpenseCategoryBloc(
      getExpenseCategories: sl(),
      createExpenseCategory: sl(),
      updateExpenseCategory: sl(),
      deleteExpenseCategory: sl(),
    ),
  );
}
