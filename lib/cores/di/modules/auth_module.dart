import 'package:get_it/get_it.dart';
import 'package:mepov/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:mepov/features/auth/data/repository/auth_repository_impl.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';
import 'package:mepov/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:mepov/features/auth/domain/usecases/login_usecase.dart';
import 'package:mepov/features/auth/domain/usecases/logout_usecase.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';

void registerAuth(GetIt sl) {
  sl.registerLazySingleton<AuthRemoteDatasource>(() => AuthRemoteDatasource(dio: sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDatasource: sl(), tokenStorage: sl()),
  );

  sl.registerLazySingleton(() => LoginUsecase(sl()));
  sl.registerLazySingleton(() => LogoutUsecase(sl()));
  sl.registerLazySingleton(() => CheckSessionUsecase(sl()));

  sl.registerFactory(
    () => AuthBloc(checkSessionUsecase: sl(), loginUsecase: sl(), logoutUsecase: sl()),
  );
}
