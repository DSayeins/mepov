import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late DashboardLocalDatasource datasource;

  final now = DateTime(2026, 11, 15, 12);

  Future<void> product(String id, String name, {String? deletedAt}) => db.insert('products', {
    'id': id, 'name': name, 'price': 1000, 'quantity': 5, 'created_at': DateTime(2026, 9).toIso8601String(),
    'deleted_at': deletedAt,
  });

  Future<void> sale(String id, {String type = 'sale', DateTime? at}) => db.insert('sales', {
    'id': id, 'type': type, 'status': 'completed', 'total': 0,
    'created_at': (at ?? DateTime(2026, 11, 10)).toIso8601String(),
  });

  Future<void> item(String id, String saleId, String productId, int quantity, {String name = 'Ancien nom'}) =>
      db.insert('sale_items', {
        'id': id, 'sale_id': saleId, 'product_id': productId, 'product_name': name,
        'quantity': quantity, 'unit_price': 1000,
      });

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = DashboardLocalDatasource(db);
    await product('p1', 'Riz 5 kg');
    await product('p2', 'Sel');
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<List<TopProduct>> top() async => (await datasource.get(now: now)).topProducts;

  test('regroupe par article sous son nom actuel, homonymes séparés', () async {
    await db.update('products', {'name': 'Riz'});
    await sale('s1');
    await item('i1', 's1', 'p1', 2, name: 'Riz 5 kg');
    await item('i2', 's1', 'p1', 1, name: 'Riz 25 kg');
    await item('i3', 's1', 'p2', 1);

    expect(await top(), const [
      TopProduct(productName: 'Riz', quantitySold: 3),
      TopProduct(productName: 'Riz', quantitySold: 1),
    ]);
  });

  test('remboursements déduits ; un article à 0 net disparaît', () async {
    await sale('s1');
    await item('i1', 's1', 'p1', 4);
    await item('i2', 's1', 'p2', 2);
    await sale('r1', type: 'refund');
    await item('i3', 'r1', 'p1', 1);
    await item('i4', 'r1', 'p2', 2);

    expect(await top(), const [TopProduct(productName: 'Riz 5 kg', quantitySold: 3)]);
  });

  test('seul le mois en cours compte', () async {
    await sale('old', at: DateTime(2026, 10, 31, 23, 59));
    await item('i1', 'old', 'p1', 9);
    await sale('s1', at: DateTime(2026, 11, 1));
    await item('i2', 's1', 'p2', 1);

    expect(await top(), const [TopProduct(productName: 'Sel', quantitySold: 1)]);
  });

  test('un article supprimé n\'est plus classé', () async {
    await db.update('products', {'deleted_at': DateTime(2026, 11, 2).toIso8601String()}, where: 'id = ?', whereArgs: ['p2']);
    await sale('s1');
    await item('i1', 's1', 'p1', 1);
    await item('i2', 's1', 'p2', 5);

    expect((await top()).map((p) => p.productName), ['Riz 5 kg']);
  });
}
