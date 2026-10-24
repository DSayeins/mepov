import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/cores/services/network_log_service.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

class _MockRemote extends Mock implements TransferRemoteDatasource {}

class _MockNetworkLog extends Mock implements NetworkLogService {}

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late TransferLocalDatasource local;
  late _MockRemote remote;
  late SyncStatusService status;
  late TransferWorker worker;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    local = TransferLocalDatasource(db);
    remote = _MockRemote();
    status = SyncStatusService();
    worker = TransferWorker(
      local: local,
      remote: remote,
      shopService: ShopService(),
      dio: Dio(),
      networkLog: _MockNetworkLog(),
      status: status,
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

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
    final pingWorker = TransferWorker(
      local: local,
      remote: remote,
      shopService: ShopService(),
      dio: dio,
      networkLog: _MockNetworkLog(),
      status: status,
    );

    expect(await pingWorker.isServerReachable(), isTrue);
    expect(ping!.receiveTimeout, const Duration(seconds: 60));
  });

  DioException answer(int code, [Map<String, dynamic>? body]) {
    final options = RequestOptions(path: '/transfers');
    return DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: code, data: body),
    );
  }

  void sendFails(DioException e) => when(
    () => remote.send(
      toShopId: any(named: 'toShopId'),
      toShopName: any(named: 'toShopName'),
      productName: any(named: 'productName'),
      quantity: any(named: 'quantity'),
    ),
  ).thenThrow(e);

  Future<void> queueSend() => local.enqueue('send', {
    'to_shop_id': 'b-2', 'to_shop': 'Boutique B', 'product_name': 'Savon', 'quantity': 2,
  });

  test('envoi différé : la destination part par son identifiant ; un élément d\'une version précédente '
      '(sans identifiant) part par son nom', () async {
    await queueSend();
    await local.enqueue('send', {'to_shop': 'Boutique C', 'product_name': 'Riz', 'quantity': 1});
    sendFails(DioException(requestOptions: RequestOptions(path: '/transfers')));

    await worker.flushQueue();

    verify(() => remote.send(toShopId: 'b-2', toShopName: 'Boutique B', productName: 'Savon', quantity: 2))
        .called(1);
    verify(() => remote.send(toShopId: null, toShopName: 'Boutique C', productName: 'Riz', quantity: 1)).called(1);
  });

  test('chaque passage rafraîchit le cache des boutiques ; un échec garde l\'ancien', () async {
    when(() => remote.getShops()).thenAnswer((_) async => [const Shop(id: 'b-2', name: 'Boutique B')]);
    await worker.refreshDestinations();
    expect(await local.getDestinations(), [const Shop(id: 'b-2', name: 'Boutique B')]);

    when(() => remote.getShops()).thenThrow(DioException(requestOptions: RequestOptions()));
    await worker.refreshDestinations();
    expect(await local.getDestinations(), hasLength(1));
  });

  test('envoi différé refusé (422) : retiré de la file et signalé avec le message du serveur', () async {
    await queueSend();
    sendFails(answer(422, {'message': 'Boutique de destination introuvable.'}));

    await worker.flushQueue();

    expect(await local.getQueue(), isEmpty);
    final issue = status.issue.value;
    expect(issue, isA<SyncTransferRejected>());
    expect(issue!.message, contains('Boutique de destination introuvable.'));
    expect(issue.message, contains('Savon'));
  });

  test('envoi différé en 401 : conservé pour être renvoyé après reconnexion', () async {
    await queueSend();
    sendFails(answer(401));

    await worker.flushQueue();

    expect(await local.getQueue(), hasLength(1));
  });

  test('envoi différé sans réponse (réseau) : conservé', () async {
    await queueSend();
    sendFails(DioException(requestOptions: RequestOptions(path: '/transfers')));

    await worker.flushQueue();

    expect(await local.getQueue(), hasLength(1));
    expect(status.issue.value, isNull);
  });

  test('acquittement refusé (404, déjà acquitté) : retiré de la file sans rien signaler', () async {
    await local.enqueue('acknowledge', {'id': '7'});
    when(() => remote.acknowledge(any())).thenThrow(answer(404));

    await worker.flushQueue();

    expect(await local.getQueue(), isEmpty);
    expect(status.issue.value, isNull);
  });
}
