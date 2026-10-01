import 'package:get_it/get_it.dart';
import 'package:mepov/features/launch/data/datasource/launch_local_datasource.dart';
import 'package:mepov/features/launch/data/repository/launch_repository_impl.dart';
import 'package:mepov/features/launch/domain/repository/launch_repository.dart';
import 'package:mepov/features/launch/domain/usecases/initialize_launch.dart';
import 'package:mepov/features/launch/presentation/bloc/launch_bloc.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerLaunch(GetIt sl, Database db) {
  sl.registerLazySingleton<LaunchLocalDatasource>(() => LaunchLocalDatasource(db));

  sl.registerLazySingleton<LaunchRepository>(
    () => LaunchRepositoryImpl(
      datasource: sl(),
      dio: sl(),
      syncWorker: sl(),
      transferWorker: sl<TransferWorker>(),
      userService: sl(),
      shopService: sl(),
    ),
  );

  sl.registerLazySingleton(() => InitializeLaunch(sl()));

  sl.registerFactory(() => LaunchBloc(initializeLaunch: sl()));
}
