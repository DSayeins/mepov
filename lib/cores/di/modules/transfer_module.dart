import 'package:get_it/get_it.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';
import 'package:mepov/features/transfer/data/repository/transfer_repository_impl.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mepov/features/transfer/domain/repository/transfer_repository.dart';
import 'package:mepov/features/transfer/domain/usecases/get_pending_transfers.dart';
import 'package:mepov/features/transfer/domain/usecases/get_transfer_destinations.dart';
import 'package:mepov/features/transfer/domain/usecases/get_transfer_history.dart';
import 'package:mepov/features/transfer/domain/usecases/send_transfer.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerTransfer(GetIt sl, Database db) {
  sl.registerLazySingleton<TransferLocalDatasource>(() => TransferLocalDatasource(db));
  sl.registerLazySingleton<TransferRemoteDatasource>(() => TransferRemoteDatasource(sl()));

  sl.registerLazySingleton<TransferRepository>(
    () => TransferRepositoryImpl(remote: sl(), local: sl()),
  );

  sl.registerLazySingleton(() => GetPendingTransfers(sl()));
  sl.registerLazySingleton(() => SendTransfer(sl()));
  sl.registerLazySingleton(() => GetTransferHistory(sl()));
  sl.registerLazySingleton(() => GetTransferDestinations(sl()));

  sl.registerFactory(() => DestinationBloc(getDestinations: sl()));

  sl.registerLazySingleton<TransferWorker>(
    () => TransferWorker(
      local: sl(),
      remote: sl(),
      shopService: sl(),
      dio: sl(),
      networkLog: sl(),
      status: sl(),
    ),
  );

  sl.registerFactory(
    () => TransferBloc(
      getPendingTransfers: sl(),
      sendTransfer: sl(),
      getTransferHistory: sl(),
      shopService: sl(),
      transferWorker: sl(),
      activityLogService: sl(),
    ),
  );
}
