import 'package:get_it/get_it.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/repository/cashier_repository_impl.dart';
import 'package:mepov/features/cashier/data/service/cashier_export_service.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerCashier(GetIt sl, Database db) {
  sl.registerLazySingleton<CashierLocalDatasource>(() => CashierLocalDatasource(db));
  sl.registerLazySingleton<CashierExportService>(() => const CashierExportService());
  sl.registerLazySingleton<CashierRepository>(
    () => CashierRepositoryImpl(localDatasource: sl(), exportService: sl()),
  );
  sl.registerLazySingleton(() => GetCashier(sl()));
  sl.registerLazySingleton(() => ExportCashier(sl()));
  sl.registerFactory(() => CashierBloc(getCashier: sl(), exportCashier: sl()));
}
