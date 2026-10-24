import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/sync/sync_service.dart';
import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mocktail/mocktail.dart';

class _MockSyncService extends Mock implements SyncService {}

void main() {
  test('ping : délais globaux du client, pas de délai court (handshake de 9 s chez un client)', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://serveur/api', receiveTimeout: const Duration(seconds: 60)));
    RequestOptions? ping;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          ping = options;
          handler.resolve(Response(requestOptions: options, statusCode: 200));
        },
      ),
    );

    final reachable = await SyncWorker(syncService: _MockSyncService(), dio: dio).isServerReachable();

    expect(reachable, isTrue);
    expect(ping!.path, ApiEndpoints.ping);
    expect(ping!.receiveTimeout, const Duration(seconds: 60));
  });
}
