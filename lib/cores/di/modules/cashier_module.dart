import 'package:get_it/get_it.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/datasource/closure_local_datasource.dart';
import 'package:mepov/features/cashier/data/repository/cashier_repository_impl.dart';
import 'package:mepov/features/cashier/data/repository/closure_repository_impl.dart';
import 'package:mepov/features/cashier/data/service/cashier_export_service.dart';
import 'package:mepov/features/cashier/data/service/ticket_z_service.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';
import 'package:mepov/features/cashier/domain/repository/closure_repository.dart';
import 'package:mepov/features/cashier/domain/usecases/close_cash_register.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_current_register.dart';
import 'package:mepov/features/cashier/domain/usecases/get_pending_closure.dart';
import 'package:mepov/features/cashier/domain/usecases/print_ticket_z.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/bloc/closure_bloc.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerCashier(GetIt sl, Database db) {
  sl.registerLazySingleton<CashierLocalDatasource>(() => CashierLocalDatasource(db));
  sl.registerLazySingleton<ClosureLocalDatasource>(() => ClosureLocalDatasource(db, sl()));
  sl.registerLazySingleton<CashierExportService>(() => const CashierExportService());
  sl.registerLazySingleton<TicketZService>(() => const TicketZService());
  sl.registerLazySingleton<CashierRepository>(
    () => CashierRepositoryImpl(localDatasource: sl(), closureDatasource: sl(), shopService: sl(), exportService: sl()),
  );
  sl.registerLazySingleton<ClosureRepository>(
    () => ClosureRepositoryImpl(localDatasource: sl(), shopService: sl(), userService: sl(), ticketZService: sl()),
  );
  sl.registerLazySingleton(() => GetCashier(sl()));
  sl.registerLazySingleton(() => ExportCashier(sl()));
  sl.registerLazySingleton(() => GetCurrentRegister(sl()));
  sl.registerLazySingleton(() => CloseCashRegister(sl()));
  sl.registerLazySingleton(() => GetPendingClosure(sl()));
  sl.registerLazySingleton(() => PrintTicketZ(sl()));
  sl.registerLazySingleton(() => ClosureGuard(sl()));
  sl.registerFactory(() => CashierBloc(getCashier: sl(), exportCashier: sl(), printTicketZ: sl()));
  sl.registerFactory(
    () => ClosureBloc(
      getCurrentRegister: sl(),
      closeCashRegister: sl(),
      printTicketZ: sl(),
      activityLogService: sl(),
    ),
  );
}
