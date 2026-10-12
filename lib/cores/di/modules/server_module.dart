import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:mepov/features/server/data/datasource/server_local_datasource.dart';
import 'package:mepov/features/server/data/repository/server_repository_impl.dart';
import 'package:mepov/features/server/domain/repository/server_repository.dart';
import 'package:mepov/features/server/domain/usecases/activate_server.dart';
import 'package:mepov/features/server/domain/usecases/add_server.dart';
import 'package:mepov/features/server/domain/usecases/delete_server.dart';
import 'package:mepov/features/server/domain/usecases/get_all_servers.dart';
import 'package:mepov/features/server/domain/usecases/update_server.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerServer(GetIt sl, Database db) {
  sl.registerLazySingleton<ServerLocalDatasource>(() => ServerLocalDatasource(db));

  sl.registerLazySingleton<ServerRepository>(
    () => ServerRepositoryImpl(datasource: sl()),
  );

  sl.registerLazySingleton(() => GetAllServers(sl()));
  sl.registerLazySingleton(() => AddServer(sl()));
  sl.registerLazySingleton(() => UpdateServer(sl()));
  sl.registerLazySingleton(() => ActivateServer(sl()));
  sl.registerLazySingleton(() => DeleteServer(sl()));

  sl.registerFactory(
    () => ServerBloc(
      getAllServers: sl(),
      addServer: sl(),
      updateServer: sl(),
      activateServer: sl(),
      deleteServer: sl(),
      dio: sl<Dio>(),
      activityLogService: sl(),
    ),
  );
}
