import 'package:get_it/get_it.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:mepov/features/backup/data/repository/backup_repository_impl.dart';
import 'package:mepov/features/backup/data/service/app_restarter.dart';
import 'package:mepov/features/backup/data/service/backup_picker_service.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';
import 'package:mepov/features/backup/domain/usecases/create_auto_backup.dart';
import 'package:mepov/features/backup/domain/usecases/create_backup.dart';
import 'package:mepov/features/backup/domain/usecases/get_auto_backups.dart';
import 'package:mepov/features/backup/domain/usecases/prepare_restore.dart';
import 'package:mepov/features/backup/domain/usecases/stage_restore.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerBackup(GetIt sl, Database db) {
  sl.registerLazySingleton<DatabaseFileValidator>(() => const DatabaseFileValidator());
  sl.registerLazySingleton<BackupPickerService>(() => const BackupPickerService());
  sl.registerLazySingleton<BackupLocalDatasource>(() => BackupLocalDatasource(db, sl()));
  sl.registerLazySingleton<BackupRepository>(() => BackupRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => CreateBackup(sl()));
  sl.registerLazySingleton(() => CreateAutoBackup(sl()));
  sl.registerLazySingleton(() => GetAutoBackups(sl()));
  sl.registerLazySingleton(() => PrepareRestore(sl()));
  sl.registerLazySingleton(() => StageRestore(sl()));
  sl.registerLazySingleton(() => AppRestarter(db: db, syncWorker: sl(), transferWorker: sl()));
  sl.registerFactory(
    () => BackupBloc(
      createBackup: sl(),
      getAutoBackups: sl(),
      prepareRestore: sl(),
      stageRestore: sl(),
      activityLogService: sl(),
    ),
  );
}
