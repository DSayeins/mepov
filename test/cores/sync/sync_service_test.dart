import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/cores/services/network_log_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_service.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_helper.dart';

class _MockDio extends Mock implements Dio {}

class _MockNetworkLog extends Mock implements NetworkLogService {}

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late _MockDio dio;
  late _MockNetworkLog log;
  late SyncStatusService status;
  late SyncService service;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    dio = _MockDio();
    log = _MockNetworkLog();
    status = SyncStatusService();
    service = SyncService(db: db, dio: dio, networkLog: log, status: status);
    when(() => dio.options).thenReturn(BaseOptions(baseUrl: 'https://falabi-corporation.com/api'));
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  void serverAnswers(int statusCode, [Object? body]) {
    final options = RequestOptions(path: '/sync');
    when(() => dio.post(any(), data: any(named: 'data'))).thenThrow(
      DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: statusCode, data: body),
      ),
    );
  }

  test('succès : aucun problème, un problème précédent est effacé', () async {
    status.report(const SyncUnauthorized());
    when(() => dio.post(any(), data: any(named: 'data')))
        .thenAnswer((_) async => Response(requestOptions: RequestOptions(path: '/sync'), statusCode: 200));

    final result = await service.replay();

    expect(result.issue, isNull);
    expect(status.issue.value, isNull);
  });

  test('suppressions logiques : les lignes supprimées partent avec leur deleted_at', () async {
    await db.insert('clients', {
      'id': 'c1', 'name': 'Awa', 'created_at': '2026-10-01T00:00:00', 'deleted_at': '2026-10-13T09:00:00',
    });
    when(() => dio.post(any(), data: any(named: 'data')))
        .thenAnswer((_) async => Response(requestOptions: RequestOptions(path: '/sync'), statusCode: 200));

    await service.replay();

    final payload = verify(() => dio.post(any(), data: captureAny(named: 'data'))).captured.single as Map;
    expect((payload['clients'] as List).single['deleted_at'], '2026-10-13T09:00:00');
  });

  test('401 : connexion expirée', () async {
    serverAnswers(401, {'message': 'Unauthenticated.'});
    final result = await service.replay();
    expect(result.issue, isA<SyncUnauthorized>());
    expect(status.issue.value, isA<SyncUnauthorized>());
  });

  test('403 : aucune boutique associée au compte', () async {
    serverAnswers(403, {'message': 'Aucune boutique associée à ce compte.'});
    expect((await service.replay()).issue, isA<SyncNoShop>());
  });

  test('422 : champs en cause journalisés', () async {
    serverAnswers(422, {
      'success': false,
      'errors': {'expenses.0.amount': ['validation.required'], 'clients.2.name': ['validation.required']},
    });

    final issue = (await service.replay()).issue;

    expect(issue, isA<SyncInvalidData>().having((i) => i.fields, 'fields', ['expenses.0.amount', 'clients.2.name']));
    verify(() => log.write(any(that: contains('expenses.0.amount')))).called(1);
  });

  test('500 : référence journalisée, nouvel essai plus tard', () async {
    serverAnswers(500, {'success': false, 'message': 'La synchronisation a échoué…', 'reference': 'ab12-cd34'});

    final result = await service.replay();

    expect(result.issue, isA<SyncServerError>().having((i) => i.reference, 'reference', 'ab12-cd34'));
    expect(result.pending, 1);
    verify(() => log.write(any(that: contains('ab12-cd34')))).called(1);
  });

  test('pas de réponse (réseau) : en attente, sans problème signalé', () async {
    when(() => dio.post(any(), data: any(named: 'data')))
        .thenThrow(DioException(requestOptions: RequestOptions(path: '/sync')));

    final result = await service.replay();

    expect(result.pending, 1);
    expect(result.issue, isNull);
    expect(result.unreachable, SyncUnreachable.network);
    expect(status.issue.value, isNull);
  });

  test('aucun serveur actif : rien n\'est envoyé, raison donnée', () async {
    when(() => dio.options).thenReturn(BaseOptions());

    final result = await service.replay();

    expect(result.pending, 1);
    expect(result.unreachable, SyncUnreachable.noServer);
    verifyNever(() => dio.post(any(), data: any(named: 'data')));
  });

  test('handshake refusé : connexion sécurisée refusée, journalisé', () async {
    when(() => dio.post(any(), data: any(named: 'data'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/sync'),
        type: DioExceptionType.connectionError,
        error: const HandshakeException('CERTIFICATE_VERIFY_FAILED'),
      ),
    );

    final result = await service.replay();

    expect(result.unreachable, SyncUnreachable.insecureConnection);
    verify(() => log.write(any(that: contains('CERTIFICATE_VERIFY_FAILED')))).called(1);
  });
}
