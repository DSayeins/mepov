import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:mepov/cores/network/dio_interceptor.dart';
import 'package:mepov/cores/services/network_log_service.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';

void registerCore(GetIt sl, {required dynamic db}) {
  sl.registerLazySingleton<ShopService>(() => ShopService());
  sl.registerLazySingleton<UserService>(() => UserService());

  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());

  sl.registerLazySingleton<TokenStorageService>(() => TokenStorageService(sl()));

  sl.registerLazySingleton<NetworkLogService>(() => NetworkLogService());

  sl.registerLazySingleton<SyncStatusService>(() => SyncStatusService());

  sl.registerLazySingleton<Dio>(() {
    final networkLog = sl<NetworkLogService>();
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );
    // Certificats vérifiés avec les autorités reconnues par le système : pas de HttpClient
    // personnalisé (un badCertificateCallback qui accepte tout permettrait une interception).

    dio.interceptors.addAll([
      DioInterceptor(
        sl(),
        status: sl(),
        onRetry: (options) => dio.fetch(options),
      ),
      // Méthode, URL et code de réponse seulement : les corps contiennent tout le payload de
      // synchronisation (noms et téléphones des clients, ventes). Les détails utiles d'une erreur de
      // synchronisation (champs en cause, référence) sont journalisés par SyncService.
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        requestHeader: false,
        responseHeader: false,
        logPrint: (o) {
          debugPrint('[Dio] $o');
          networkLog.write(o);
        },
      ),
    ]);
    return dio;
  });
}
