import 'package:get_it/get_it.dart';
import 'package:mepov/features/user/data/datasource/user_local_datasource.dart';
import 'package:mepov/features/user/data/repository/user_repository_impl.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';
import 'package:mepov/features/user/domain/usecases/authenticate_by_pin.dart';
import 'package:mepov/features/user/domain/usecases/create_user.dart';
import 'package:mepov/features/user/domain/usecases/delete_user.dart';
import 'package:mepov/features/user/domain/usecases/get_users.dart';
import 'package:mepov/features/user/domain/usecases/has_users.dart';
import 'package:mepov/features/user/presentation/bloc/user_setup_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerUser(GetIt sl, Database db) {
  sl.registerLazySingleton<UserLocalDatasource>(() => UserLocalDatasource(db));
  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetUsers(sl()));
  sl.registerLazySingleton(() => CreateUser(sl()));
  sl.registerLazySingleton(() => DeleteUser(sl()));
  sl.registerLazySingleton(() => AuthenticateByPin(sl()));
  sl.registerLazySingleton(() => HasUsers(sl()));
  sl.registerFactory(() => UserSetupBloc(createUser: sl()));
}
