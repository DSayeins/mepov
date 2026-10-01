import 'package:get_it/get_it.dart';
import 'package:mepov/features/credit/data/datasource/credit_local_datasource.dart';
import 'package:mepov/features/credit/data/repository/credit_repository_impl.dart';
import 'package:mepov/features/credit/domain/repository/credit_repository.dart';
import 'package:mepov/features/credit/data/services/credit_export_service.dart';
import 'package:mepov/features/credit/domain/usecases/export_credits.dart';
import 'package:mepov/features/credit/domain/usecases/get_credits.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerCredit(GetIt sl, Database db) {
  sl.registerLazySingleton<CreditLocalDatasource>(() => CreditLocalDatasource(db));
  sl.registerLazySingleton<CreditExportService>(() => const CreditExportService());

  sl.registerLazySingleton<CreditRepository>(() => CreditRepositoryImpl(localDatasource: sl(), exportService: sl()));

  sl.registerLazySingleton(() => GetCredits(sl()));
  sl.registerLazySingleton(() => ExportCredits(sl()));

  sl.registerFactory(() => CreditBloc(getCredits: sl(), exportCredits: sl()));
  sl.registerLazySingleton(() => CreditCountCubit(sl()));
}
