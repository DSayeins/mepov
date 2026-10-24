import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:mepov/cores/network/dio_interceptor.dart';
import 'package:mepov/cores/network/ipv4_connection.dart';
import 'package:mepov/cores/network/trusted_roots.dart';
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
        // Réseaux lents : chez un client, le seul handshake TLS prend 8 à 9 s ; la synchronisation
        // envoie toute la base et le serveur doit la traiter avant de répondre.
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );
    // Certificats vérifiés avec les autorités du système, plus la racine Let's Encrypt embarquée
    // (absente du magasin Windows de certains postes). Jamais de badCertificateCallback qui
    // accepte tout : il permettrait une interception.
    // Connexions en IPv4 : un poste client à l'IPv6 défaillant n'obtenait jamais de réponse.
    final securityContext = appSecurityContext();
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () =>
          HttpClient(context: securityContext)..connectionFactory = ipv4ConnectionFactory(securityContext),
    );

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
