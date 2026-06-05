import 'package:get_it/get_it.dart';
import 'package:mepov/features/expense/data/datasource/expense_local_datasource.dart';
import 'package:mepov/features/expense/data/datasource/expense_remote_datasource.dart';
import 'package:mepov/features/expense/data/repository/expense_repository_impl.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';
import 'package:mepov/features/expense/domain/usecases/create_expense.dart';
import 'package:mepov/features/expense/domain/usecases/delete_expense.dart';
import 'package:mepov/features/expense/domain/usecases/get_expenses.dart';
import 'package:mepov/features/expense/domain/usecases/update_expense.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerExpense(GetIt sl, Database db) {
  sl.registerLazySingleton<ExpenseLocalDatasource>(() => ExpenseLocalDatasource(db));
  sl.registerLazySingleton<ExpenseRemoteDatasource>(() => ExpenseRemoteDatasource(dio: sl()));

  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(remoteDatasource: sl(), localDatasource: sl()),
  );

  sl.registerLazySingleton(() => GetExpenses(sl()));
  sl.registerLazySingleton(() => CreateExpense(sl()));
  sl.registerLazySingleton(() => UpdateExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));

  sl.registerFactory(
    () => ExpenseBloc(
      getExpenses:   sl(),
      createExpense: sl(),
      updateExpense: sl(),
      deleteExpense: sl(),
    ),
  );
}
