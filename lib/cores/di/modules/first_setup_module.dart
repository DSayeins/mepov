import 'package:get_it/get_it.dart';
import 'package:mepov/features/first_setup/data/datasource/first_setup_local_datasource.dart';
import 'package:mepov/features/first_setup/data/repository/first_setup_repository_impl.dart';
import 'package:mepov/features/first_setup/domain/repository/first_setup_repository.dart';
import 'package:mepov/features/first_setup/domain/usecases/create_admin_user.dart';
import 'package:mepov/features/first_setup/domain/usecases/mark_configured.dart';
import 'package:mepov/features/first_setup/domain/usecases/save_server.dart';
import 'package:mepov/features/first_setup/domain/usecases/save_shop.dart';
import 'package:mepov/features/first_setup/presentation/bloc/first_setup_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerFirstSetup(GetIt sl, Database db) {
  sl.registerLazySingleton<FirstSetupLocalDatasource>(() => FirstSetupLocalDatasource(db));
  sl.registerLazySingleton<FirstSetupRepository>(() => FirstSetupRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateAdminUser(sl()));
  sl.registerLazySingleton(() => SaveServer(sl()));
  sl.registerLazySingleton(() => SaveShop(sl()));
  sl.registerLazySingleton(() => MarkConfigured(sl()));
  sl.registerFactory(() => FirstSetupBloc(createAdminUser: sl(), saveServer: sl(), saveShop: sl(), markConfigured: sl(), activityLogService: sl()));
}
