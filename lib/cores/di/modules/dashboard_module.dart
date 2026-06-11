import 'package:get_it/get_it.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_local_datasource.dart';
import 'package:mepov/features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerDashboard(GetIt sl, Database db) {
  sl.registerLazySingleton<DashboardLocalDatasource>(() => DashboardLocalDatasource(db));
  sl.registerLazySingleton<DashboardRepository>(() => DashboardRepositoryImpl(localDatasource: sl()));
  sl.registerLazySingleton(() => GetDashboard(sl()));
  sl.registerFactory(() => DashboardBloc(getDashboard: sl()));
}
