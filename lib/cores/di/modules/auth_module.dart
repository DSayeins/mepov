import 'package:get_it/get_it.dart';
import 'package:mepov/features/auth/data/datasource/auth_local_datasource.dart';
import 'package:mepov/features/auth/data/repository/auth_repository_impl.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';
import 'package:mepov/features/auth/domain/usecases/authenticate_by_pin.dart' show AuthenticateByCredentials;
import 'package:mepov/features/auth/domain/usecases/logout.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerAuth(GetIt sl, Database db) {
  sl.registerLazySingleton<AuthLocalDatasource>(() => AuthLocalDatasource(db));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => AuthenticateByCredentials(sl()));
  sl.registerLazySingleton(() => Logout(sl()));
  sl.registerLazySingleton(
    () => AuthBloc(
      authenticateByCredentials: sl(),
      logout: sl(),
      activityLogService: sl<ActivityLogService>(),
    ),
  );
}
