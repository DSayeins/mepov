import 'package:get_it/get_it.dart';
import 'package:mepov/features/client/data/datasource/client_local_datasource.dart';
import 'package:mepov/features/client/data/repository/client_repository_impl.dart';
import 'package:mepov/features/client/domain/repository/client_repository.dart';
import 'package:mepov/features/client/domain/usecases/create_client.dart';
import 'package:mepov/features/client/domain/usecases/delete_client.dart';
import 'package:mepov/features/client/domain/usecases/get_clients.dart';
import 'package:mepov/features/client/domain/usecases/update_client.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerClient(GetIt sl, Database db) {
  sl.registerLazySingleton<ClientLocalDatasource>(() => ClientLocalDatasource(db));

  sl.registerLazySingleton<ClientRepository>(
    () => ClientRepositoryImpl(localDatasource: sl()),
  );

  sl.registerLazySingleton(() => GetClients(sl()));
  sl.registerLazySingleton(() => CreateClient(sl()));
  sl.registerLazySingleton(() => UpdateClient(sl()));
  sl.registerLazySingleton(() => DeleteClient(sl()));

  sl.registerFactory(
    () => ClientBloc(
      getClients:    sl(),
      createClient:  sl(),
      updateClient:  sl(),
      deleteClient:  sl(),
      activityLogService: sl(),
    ),
  );
}
