import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late TransferLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = TransferLocalDatasource(db);
    await db.insert('products', {
      'id': 'p1', 'name': 'Riz 5 kg', 'price': 4500, 'quantity': 6, 'created_at': '2026-10-01T00:00:00',
    });
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('envoi au-delà du stock restant : la quantité envoyée est retirée, le stock passe sous 0', () async {
    await datasource.decrementStock('Riz 5 kg', 10, 'Boutique B');

    final product = (await db.query('products', where: 'id = ?', whereArgs: ['p1'])).single;
    final movement = (await db.query('movements', where: 'product_id = ?', whereArgs: ['p1'])).single;
    // Le stock et l'historique racontent la même chose : 6 − 10.
    expect(product['quantity'], -4);
    expect(movement['quantity'], 10);
    expect(movement['type'], 'stock_out');
    expect(movement['source'], 'transfer');
  });

  test('un transfert reçu crée un mouvement d\'entrée de source « transfert »', () async {
    await datasource.createStockMovement('Riz 5 kg', 3, 'Boutique B');

    final movement = (await db.query('movements', where: 'product_id = ?', whereArgs: ['p1'])).single;
    expect(movement['type'], 'stock_in');
    expect(movement['source'], 'transfer');
  });
}
