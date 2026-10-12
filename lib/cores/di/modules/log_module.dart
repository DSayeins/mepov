import 'package:get_it/get_it.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/data/repository/activity_log_repository_impl.dart';
import 'package:mepov/features/log/domain/repository/activity_log_repository.dart';
import 'package:mepov/features/log/domain/usecases/get_activity_logs.dart';
import 'package:mepov/features/log/domain/usecases/purge_activity_logs.dart';
import 'package:mepov/features/log/presentation/bloc/log_bloc.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerLog(GetIt sl, Database db) {
  sl.registerLazySingleton<ActivityLogLocalDatasource>(() => ActivityLogLocalDatasource(db));
  sl.registerLazySingleton<ActivityLogRepository>(() => ActivityLogRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetActivityLogs(sl()));
  sl.registerLazySingleton(() => PurgeActivityLogs(sl()));
  sl.registerLazySingleton(() => ActivityLogService(sl(), sl<UserService>()));
  sl.registerFactory(() => LogBloc(getActivityLogs: sl()));
}
