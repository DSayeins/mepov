import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/services/token_storage_service.dart';

class DioInterceptor extends Interceptor {
  const DioInterceptor(this._tokenStorage);

  final TokenStorageService _tokenStorage;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokenStorage.get();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _tokenStorage.delete();
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: const ServerFailure(message: AppTexts.authSessionExpired),
          response: err.response,
          type: err.type,
        ),
      );
    }
    handler.next(err);
  }
}
