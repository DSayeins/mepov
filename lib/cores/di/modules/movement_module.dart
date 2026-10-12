import 'package:get_it/get_it.dart';
import 'package:mepov/features/movement/data/datasource/movement_local_datasource.dart';
import 'package:mepov/features/movement/data/repository/movement_repository_impl.dart';
import 'package:mepov/features/movement/data/service/movement_export_service.dart';
import 'package:mepov/features/movement/domain/repository/movement_repository.dart';
import 'package:mepov/features/movement/domain/usecases/create_movement.dart';
import 'package:mepov/features/movement/domain/usecases/export_movements.dart';
import 'package:mepov/features/movement/domain/usecases/get_movements_by_product.dart';
import 'package:mepov/features/movement/domain/usecases/update_movement.dart';
import 'package:mepov/features/movement/presentation/bloc/movement_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerMovement(GetIt sl, Database db) {
  sl.registerLazySingleton<MovementLocalDatasource>(() => MovementLocalDatasource(db));

  sl.registerLazySingleton<MovementExportService>(() => const MovementExportService());

  sl.registerLazySingleton<MovementRepository>(() => MovementRepositoryImpl(localDatasource: sl(), exportService: sl()));

  sl.registerLazySingleton(() => GetMovementsByProduct(sl()));
  sl.registerLazySingleton(() => CreateMovement(sl()));
  sl.registerLazySingleton(() => UpdateMovement(sl()));
  sl.registerLazySingleton(() => ExportMovements(sl()));

  sl.registerFactory(() => MovementBloc(
    getMovementsByProduct: sl(),
    createMovement: sl(),
    updateMovement: sl(),
    exportMovements: sl(),
    activityLogService: sl(),
  ));
}
