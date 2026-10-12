import 'package:get_it/get_it.dart';
import 'package:mepov/features/expense_category/data/datasource/expense_category_local_datasource.dart';
import 'package:mepov/features/expense_category/data/repository/expense_category_repository_impl.dart';
import 'package:mepov/features/expense_category/domain/repository/expense_category_repository.dart';
import 'package:mepov/features/expense_category/domain/usecases/create_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/delete_expense_category.dart';
import 'package:mepov/features/expense_category/domain/usecases/get_expense_categories.dart';
import 'package:mepov/features/expense_category/domain/usecases/update_expense_category.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerExpenseCategory(GetIt sl, Database db) {
  sl.registerLazySingleton<ExpenseCategoryLocalDatasource>(() => ExpenseCategoryLocalDatasource(db));

  sl.registerLazySingleton<ExpenseCategoryRepository>(() => ExpenseCategoryRepositoryImpl(sl()));

  sl.registerLazySingleton(() => GetExpenseCategories(sl()));
  sl.registerLazySingleton(() => CreateExpenseCategory(sl()));
  sl.registerLazySingleton(() => UpdateExpenseCategory(sl()));
  sl.registerLazySingleton(() => DeleteExpenseCategory(sl()));

  sl.registerFactory(
    () => ExpenseCategoryBloc(
      getExpenseCategories: sl(),
      createExpenseCategory: sl(),
      updateExpenseCategory: sl(),
      deleteExpenseCategory: sl(),
      activityLogService: sl(),
    ),
  );
}
