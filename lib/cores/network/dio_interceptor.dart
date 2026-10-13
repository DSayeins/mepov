import 'package:dio/dio.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';

class DioInterceptor extends Interceptor {
  const DioInterceptor(
    this._tokenStorage, {
    this.status,
    this.onRefreshToken,
    this.onRetry,
  });

  final TokenStorageService _tokenStorage;

  /// Reçoit la connexion expirée (401), pour l'afficher dans la barre du haut.
  final SyncStatusService? status;
  final Future<String?> Function()? onRefreshToken;
  final Future<Response<dynamic>> Function(RequestOptions)? onRetry;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokenStorage.get();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    if (statusCode == 401) {
      final isLoginRequest = err.requestOptions.path == ApiEndpoints.login;
      if (!isLoginRequest && onRefreshToken != null && onRetry != null) {
        try {
          final token = await onRefreshToken!();
          if (token != null) {
            err.requestOptions.headers['Authorization'] = 'Bearer $token';
            final response = await onRetry!(err.requestOptions);
            handler.resolve(response);
            return;
          }
        } catch (_) {}
      }
      // Token expiré (90 jours sans usage), révoqué ou régénéré : le garder ferait échouer chaque
      // appel en silence. Un 401 sur la connexion elle-même signale seulement de mauvais identifiants.
      if (!isLoginRequest) {
        await _tokenStorage.delete();
        status?.report(const SyncUnauthorized());
      }
    }
    handler.next(err);
  }
}
