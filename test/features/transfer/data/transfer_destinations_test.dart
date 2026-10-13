import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';
import 'package:mepov/features/transfer/data/repository/transfer_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

class _MockDio extends Mock implements Dio {}

class _MockRemote extends Mock implements TransferRemoteDatasource {}

/// Boutiques de destination : liste du serveur (GET /api/shops), mise en cache pour le hors ligne.
void main() {
  setUpAll(initSqliteFfi);

  const est = Shop(id: 'b-est', name: 'Boutique Est');
  const nord = Shop(id: 'b-nord', name: 'Boutique Nord');

  test('lecture de GET /api/shops', () async {
    final dio = _MockDio();
    when(() => dio.get(ApiEndpoints.shops)).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: {
          'success': true,
          'data': [
            {'id': 'b-est', 'name': 'Boutique Est'},
            {'id': 'b-nord', 'name': 'Boutique Nord'},
          ],
        },
      ),
    );

    expect(await TransferRemoteDatasource(dio).getShops(), [est, nord]);
  });

  group('cache', () {
    late Directory dir;
    late Database db;
    late TransferLocalDatasource local;
    late _MockRemote remote;
    late TransferRepositoryImpl repository;

    setUp(() async {
      dir = await createTempDir();
      db = await LocalDatabaseService.openAt(dir.path);
      local = TransferLocalDatasource(db);
      remote = _MockRemote();
      repository = TransferRepositoryImpl(remote: remote, local: local);
    });

    tearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });

    test('la liste remplace le cache précédent, triée par nom', () async {
      await local.saveDestinations([const Shop(id: 'ancienne', name: 'Ancienne')]);
      await local.saveDestinations([nord, est]);
      expect(await local.getDestinations(), [est, nord]);
    });

    test('serveur joignable : liste à jour, mise en cache', () async {
      when(() => remote.getShops()).thenAnswer((_) async => [est, nord]);

      final result = await repository.getDestinations();

      expect(result.getOrElse(() => []), [est, nord]);
      expect(await local.getDestinations(), [est, nord]);
    });

    test('serveur injoignable : liste en cache', () async {
      await local.saveDestinations([est]);
      when(() => remote.getShops()).thenThrow(DioException(requestOptions: RequestOptions()));

      final result = await repository.getDestinations();

      expect(result.getOrElse(() => []), [est]);
    });

    test('cache illisible : DatabaseFailure', () async {
      when(() => remote.getShops()).thenThrow(DioException(requestOptions: RequestOptions()));
      await db.close();

      final failure = (await repository.getDestinations()).fold((f) => f, (_) => null);
      expect(failure, isA<DatabaseFailure>());
    });
  });
}
