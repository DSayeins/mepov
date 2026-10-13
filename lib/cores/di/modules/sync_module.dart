import 'package:get_it/get_it.dart';
import 'package:mepov/cores/sync/sync_service.dart';
import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/sync/data/repository/sync_repository_impl.dart';
import 'package:mepov/features/sync/domain/repository/sync_repository.dart';
import 'package:mepov/features/sync/domain/usecases/sync_data.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerSync(GetIt sl, Database db) {
  sl.registerLazySingleton<SyncService>(
    () => SyncService(db: db, dio: sl(), networkLog: sl(), status: sl()),
  );

  sl.registerLazySingleton<SyncWorker>(() => SyncWorker(syncService: sl(), dio: sl()));

  sl.registerLazySingleton<SyncRepository>(() => SyncRepositoryImpl(syncService: sl()));

  sl.registerLazySingleton(() => SyncData(sl()));

  sl.registerFactory(() => SyncBloc(syncData: sl()));
}
