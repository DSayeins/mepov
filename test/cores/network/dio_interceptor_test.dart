import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/network/dio_interceptor.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokenStorage extends Mock implements TokenStorageService {}

class _MockHandler extends Mock implements ErrorInterceptorHandler {}

void main() {
  late _MockTokenStorage tokens;
  late SyncStatusService status;
  late DioInterceptor interceptor;

  setUpAll(() => registerFallbackValue(DioException(requestOptions: RequestOptions())));

  setUp(() {
    tokens = _MockTokenStorage();
    status = SyncStatusService();
    interceptor = DioInterceptor(tokens, status: status);
    when(() => tokens.delete()).thenAnswer((_) async {});
  });

  DioException error(String path, int code) {
    final options = RequestOptions(path: path);
    return DioException(requestOptions: options, response: Response(requestOptions: options, statusCode: code));
  }

  test('401 sur une route de l\'API : token supprimé, connexion expirée signalée', () async {
    final handler = _MockHandler();
    await interceptor.onError(error(ApiEndpoints.transferPending, 401), handler);

    verify(() => tokens.delete()).called(1);
    expect(status.issue.value, isA<SyncUnauthorized>());
    verify(() => handler.next(any())).called(1);
  });

  test('401 sur la connexion elle-même : mauvais identifiants, le token est conservé', () async {
    await interceptor.onError(error(ApiEndpoints.login, 401), _MockHandler());

    verifyNever(() => tokens.delete());
    expect(status.issue.value, isNull);
  });

  test('autre erreur : rien n\'est supprimé', () async {
    await interceptor.onError(error(ApiEndpoints.sync, 500), _MockHandler());
    verifyNever(() => tokens.delete());
  });
}
