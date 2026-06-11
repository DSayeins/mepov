import 'package:get_it/get_it.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:mepov/features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'package:mepov/features/dashboard/data/service/dashboard_cache_service.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';

void registerDashboard(GetIt sl) {
  sl.registerLazySingleton<DashboardCacheService>(() => DashboardCacheService());
  sl.registerLazySingleton<DashboardRemoteDatasource>(
    () => DashboardRemoteDatasource(dio: sl()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(remoteDatasource: sl(), cache: sl()),
  );
  sl.registerLazySingleton(() => GetDashboard(sl()));
  sl.registerFactory(() => DashboardBloc(getDashboard: sl()));
}
