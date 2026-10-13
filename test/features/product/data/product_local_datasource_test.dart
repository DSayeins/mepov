import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late ProductLocalDatasource datasource;

  Future<void> product(String id) => db.insert('products', {
    'id': id, 'name': 'Produit $id', 'price': 1000, 'quantity': 5, 'created_at': '2026-10-01T00:00:00',
  });

  Future<void> movement(String id, String productId) => db.insert('movements', {
    'id': id, 'product_id': productId, 'type': 'stock_in', 'quantity': 5, 'created_at': '2026-10-01T00:00:00',
  });

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = ProductLocalDatasource(db);
    await product('p1');
    await product('p2');
    await movement('m1', 'p1');
    await movement('m2', 'p2');
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  // Le repository refuse la suppression d'un produit qui a des mouvements : pas de mouvement orphelin.
  test('hasMovements : vrai seulement pour un produit qui a des mouvements', () async {
    await product('p3');
    expect(await datasource.hasMovements('p1'), isTrue);
    expect(await datasource.hasMovements('p3'), isFalse);
  });
}
