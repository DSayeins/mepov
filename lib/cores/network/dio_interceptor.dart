import 'package:dio/dio.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/token_storage_service.dart';

class DioInterceptor extends Interceptor {
  const DioInterceptor(
    this._tokenStorage, {
    this.onRefreshToken,
    this.onRetry,
  });

  final TokenStorageService _tokenStorage;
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
    if (err.response?.statusCode == 401) {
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
      await _tokenStorage.delete();
    }
    handler.next(err);
  }
}
