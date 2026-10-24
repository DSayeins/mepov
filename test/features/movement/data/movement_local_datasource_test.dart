import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/stock_exception.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/movement/data/datasource/movement_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late MovementLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = MovementLocalDatasource(db);
    await db.insert('products', {
      'id': 'p1', 'name': 'Riz 5 kg', 'price': 4500, 'quantity': 10, 'created_at': '2026-10-01T00:00:00',
    });
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Movement movement(String id, MovementType type, int quantity) =>
      Movement(id: id, productId: 'p1', type: type, quantity: quantity, createdAt: DateTime(2026, 10, 13));

  Future<int> stock() async => (await db.query('products', where: 'id = ?', whereArgs: ['p1'])).single['quantity'] as int;

  test('entrée, sortie et ajustement mettent le stock à jour', () async {
    await datasource.create(movement('m1', MovementType.stockIn, 5));
    expect(await stock(), 15);
    await datasource.create(movement('m2', MovementType.stockOut, 15));
    expect(await stock(), 0);
    await datasource.create(movement('m3', MovementType.adjustment, 8));
    expect(await stock(), 8);
  });

  test('sortie supérieure au stock : refusée, rien n\'est écrit', () async {
    await expectLater(
      datasource.create(movement('m1', MovementType.stockOut, 11)),
      throwsA(isA<InsufficientStockException>().having((e) => e.available, 'available', 10)),
    );
    expect(await stock(), 10);
    expect(await datasource.getByProduct('p1'), isEmpty);
  });

  test('modification : seuls origine, destination et motif changent, le stock reste juste', () async {
    await datasource.create(movement('m1', MovementType.stockIn, 5));

    await datasource.update(
      movement('m1', MovementType.stockOut, 99).copyWith(origin: 'Fournisseur A', reason: 'Réassort'),
    );

    final saved = (await datasource.getByProduct('p1')).single;
    expect(saved.type, MovementType.stockIn);
    expect(saved.quantity, 5);
    expect(saved.origin, 'Fournisseur A');
    expect(saved.reason, 'Réassort');
    expect(await stock(), 15);
  });
}
