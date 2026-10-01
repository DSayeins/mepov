import 'package:get_it/get_it.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/payment/data/datasource/payment_local_datasource.dart';
import 'package:mepov/features/payment/data/repository/payment_repository_impl.dart';
import 'package:mepov/features/payment/domain/repository/payment_repository.dart';
import 'package:mepov/features/payment/domain/usecases/create_payment.dart';
import 'package:mepov/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerPayment(GetIt sl, Database db) {
  sl.registerLazySingleton<PaymentLocalDatasource>(() => PaymentLocalDatasource(db));
  sl.registerLazySingleton<PaymentRepository>(() => PaymentRepositoryImpl(localDatasource: sl()));
  sl.registerLazySingleton(() => CreatePayment(sl()));
  sl.registerFactory(
    () => PaymentBloc(
      createPayment: sl(),
      creditCountCubit: sl<CreditCountCubit>(),
      activityLogService: sl<ActivityLogService>(),
    ),
  );
}
