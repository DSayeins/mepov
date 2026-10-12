import 'package:get_it/get_it.dart';
import 'package:mepov/features/recipient/data/datasource/recipient_local_datasource.dart';
import 'package:mepov/features/recipient/data/repository/recipient_repository_impl.dart';
import 'package:mepov/features/recipient/domain/repository/recipient_repository.dart';
import 'package:mepov/features/recipient/domain/usecases/create_recipient.dart';
import 'package:mepov/features/recipient/domain/usecases/delete_recipient.dart';
import 'package:mepov/features/recipient/domain/usecases/get_recipients.dart';
import 'package:mepov/features/recipient/presentation/bloc/recipient_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerRecipient(GetIt sl, Database db) {
  sl.registerLazySingleton<RecipientLocalDatasource>(() => RecipientLocalDatasource(db));
  sl.registerLazySingleton<RecipientRepository>(() => RecipientRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetRecipients(sl()));
  sl.registerLazySingleton(() => CreateRecipient(sl()));
  sl.registerLazySingleton(() => DeleteRecipient(sl()));
  sl.registerFactory(
    () => RecipientBloc(
      getRecipients: sl(),
      createRecipient: sl(),
      deleteRecipient: sl(),
      activityLogService: sl(),
    ),
  );
}
