import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/client/data/datasource/client_local_datasource.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_local_datasource.dart';
import 'package:mepov/features/expense/data/datasource/expense_local_datasource.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/sale/data/datasource/sale_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/sqlite_test_helper.dart';

/// Suppressions logiques (`deleted_at`) : produits, dépenses et clients restent en base, masqués des
/// écrans de gestion et des totaux, visibles dans l'historique, et synchronisés.
void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    await db.insert('products', {
      'id': 'p1', 'name': 'Riz 5 kg', 'price': 4500, 'quantity': 0, 'alert_threshold': 5,
      'created_at': '2026-10-01T00:00:00',
    });
    await db.insert('expenses', {
      'id': 'd1', 'amount': 2000, 'category': 'Transport', 'created_at': '2026-10-13T09:00:00',
    });
    await db.insert('clients', {'id': 'c1', 'name': 'Awa', 'created_at': '2026-10-01T00:00:00'});
    await db.insert('sales', {
      'id': 's1', 'type': 'credit', 'status': 'deferred', 'total': 4500, 'client_id': 'c1',
      'created_at': '2026-10-13T10:00:00',
    });
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<Object?> deletedAt(String table, String id) async =>
      (await db.query(table, where: 'id = ?', whereArgs: [id])).single['deleted_at'];

  group('produits', () {
    late ProductLocalDatasource products;

    setUp(() async {
      products = ProductLocalDatasource(db);
      await products.delete('p1');
    });

    test('supprimer renseigne deleted_at, la ligne reste en base', () async {
      expect(await deletedAt('products', 'p1'), isNotNull);
    });

    test('masqué : liste, détail, doublons, produits peu mouvementés', () async {
      expect(await products.getAll(), isEmpty);
      expect(await products.getById('p1'), isNull);
      expect(await products.findSimilar(name: 'riz 5 kg'), isNull);
      expect(await products.getLowMovementProducts(), isEmpty);
    });

    test('un transfert reçu ne réutilise pas le produit supprimé', () async {
      final id = await TransferLocalDatasource(db).findOrCreateProductId('Riz 5 kg');
      expect(id, isNot('p1'));
    });
  });

  test('dépenses : masquées de la liste et des totaux de caisse', () async {
    final expenses = ExpenseLocalDatasource(db);
    await expenses.delete('d1');

    expect(await deletedAt('expenses', 'd1'), isNotNull);
    expect(await expenses.getAll(), isEmpty);
    final day = (await CashierLocalDatasource(db).getAll()).where((e) => e.id == '2026-10-13').single;
    expect(day.expense, 0);
    expect(day.expenseItems, isEmpty);
  });

  test('clients : masqués de la liste, nom conservé dans l\'historique des ventes', () async {
    final clients = ClientLocalDatasource(db);
    await clients.delete('c1');

    expect(await deletedAt('clients', 'c1'), isNotNull);
    expect(await clients.getAll(), isEmpty);
    expect((await SaleLocalDatasource(db).getAll()).single.client?.name, 'Awa');
  });

  test('tableau de bord : clients et stocks bas comptent les lignes actives seulement', () async {
    await ClientLocalDatasource(db).delete('c1');
    await ProductLocalDatasource(db).delete('p1');

    final data = await DashboardLocalDatasource(db).get();
    expect(data.clientsCount, 0);
    expect(data.lowStockCount, 0);
  });
}
