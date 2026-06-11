import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:mepov/cores/network/dio_interceptor.dart';
import 'package:mepov/cores/services/server_auth_service.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/cores/services/user_service.dart';

void registerCore(GetIt sl, {required dynamic db}) {
  sl.registerLazySingleton<ShopService>(() => ShopService());
  sl.registerLazySingleton<UserService>(() => UserService());

  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());

  sl.registerLazySingleton<TokenStorageService>(() => TokenStorageService(sl()));

  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );
    dio.interceptors.addAll([
      DioInterceptor(
        sl(),
        onRefreshToken: () => sl<ServerAuthService>().login(),
        onRetry: (options) => dio.fetch(options),
      ),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: false,
        responseHeader: false,
        logPrint: (o) => debugPrint('[Dio] $o'),
      ),
    ]);
    return dio;
  });
}
