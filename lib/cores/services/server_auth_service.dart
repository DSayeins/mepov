import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/features/server/data/datasource/server_local_datasource.dart';

class ServerAuthService {
  const ServerAuthService({
    required ServerLocalDatasource serverDatasource,
    required TokenStorageService tokenStorage,
  })  : _serverDatasource = serverDatasource,
        _tokenStorage = tokenStorage;

  final ServerLocalDatasource  _serverDatasource;
  final TokenStorageService    _tokenStorage;

  /// Connexion manuelle avec les credentials fournis.
  /// Retourne le token si succès, null sinon.
  Future<String?> login({required String email, required String password}) async {
    final server = await _serverDatasource.getActiveServer();
    if (server == null) return null;

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: server.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        ),
      );
      (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        final context = SecurityContext(withTrustedRoots: false);
        return HttpClient(context: context)
          ..badCertificateCallback = (cert, host, port) => true;
      };

      final response = await dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      final body  = response.data as Map<String, dynamic>?;
      final token = (body?['data'] as Map<String, dynamic>?)?['token'] as String?;
      if (token != null) await _tokenStorage.save(token);
      return token;
    } catch (_) {
      return null;
    }
  }
}
