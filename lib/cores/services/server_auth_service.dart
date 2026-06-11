import 'package:dio/dio.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/features/server/data/datasource/server_local_datasource.dart';

class ServerAuthService {
  const ServerAuthService({
    required ServerLocalDatasource serverDatasource,
    required TokenStorageService tokenStorage,
  })  : _serverDatasource = serverDatasource,
        _tokenStorage = tokenStorage;

  final ServerLocalDatasource _serverDatasource;
  final TokenStorageService _tokenStorage;

  Future<String?> login() async {
    final server = await _serverDatasource.getActiveServer();
    if (server == null || server.email == null || server.password == null) return null;

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: server.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        ),
      );
      final response = await dio.post(
        ApiEndpoints.login,
        data: {'email': server.email, 'password': server.password},
      );
      final body = response.data as Map<String, dynamic>?;
      final token = (body?['data'] as Map<String, dynamic>?)?['token'] as String?;
      if (token != null) await _tokenStorage.save(token);
      return token;
    } catch (_) {
      return null;
    }
  }
}
