import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/product.dart';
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

  Future<void> sale(String id, {String type = 'sale', DateTime? at, int total = 0}) => db.insert('sales', {
    'id': id, 'type': type, 'status': 'completed', 'total': total,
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

  test('ventes et chiffre d\'affaires : seulement la journée de référence', () async {
    await sale('hier', at: DateTime(2026, 11, 14, 23, 59), total: 7000);
    await sale('matin', at: DateTime(2026, 11, 15, 0, 0), total: 3000);
    await sale('soir', at: DateTime(2026, 11, 15, 23, 59), total: 2000);
    await sale('demain', at: DateTime(2026, 11, 16), total: 9000);

    final data = await datasource.get(now: now);
    expect(data.salesCount, 2);
    expect(data.ca, 5000);
  });

  test("chiffre d'affaires : les remboursements sont déduits, carte et graphique mensuel", () async {
    await sale('s1', at: now, total: 10000);
    await sale('c1', type: 'credit', at: now, total: 4000);
    await sale('r1', type: 'refund', at: now, total: 10000);

    final data = await datasource.get(now: now);
    // Point 3 : le remboursement n'est pas compté comme une vente.
    expect(data.salesCount, 2);
    expect(data.ca, 4000);
    expect(data.stats[now.month], 4000);
  });

  test('encaissé du jour : paiements de la journée, une seule fois, moins les remboursements', () async {
    Future<void> payment(String id, String saleId, int amount, {DateTime? at}) => db.insert('payments', {
      'id': id, 'sale_id': saleId, 'amount': amount, 'payment_method': 'cash',
      'created_at': (at ?? now).toIso8601String(),
    });

    // Vente comptant du jour et son paiement : 10 000 encaissés, pas 20 000.
    await sale('s1', at: now, total: 10000);
    await payment('pay1', 's1', 10000);
    // Règlement aujourd'hui d'un crédit plus ancien.
    await sale('cr', type: 'credit', at: DateTime(2026, 10, 1), total: 5000);
    await payment('pay2', 'cr', 2000);
    // Paiement d'hier : hors journée.
    await payment('pay3', 'cr', 1000, at: DateTime(2026, 11, 14, 18));
    // Remboursement du jour : dépense liée à la vente.
    await sale('r1', type: 'refund', at: now, total: 3000);
    await db.insert('expenses', {
      'id': 'e1', 'amount': 3000, 'category': 'Remboursement', 'created_at': now.toIso8601String(),
      'sale_id': 'r1', 'payment_method': 'cash',
    });

    expect((await datasource.get(now: now)).totalEncaisse, 10000 + 2000 - 3000);
  });

  test('stock faible : même règle que Product.isLowStock, rupture à seuil 0 comprise', () async {
    // p1 et p2 (setUp) : stock 5, seuil 0 → pas en alerte.
    Future<void> stocked(String id, int quantity, int threshold) => db.insert('products', {
      'id': id, 'name': id, 'price': 1000, 'quantity': quantity, 'alert_threshold': threshold,
      'created_at': DateTime(2026, 9).toIso8601String(),
    });
    await stocked('rupture', 0, 0);
    await stocked('negatif', -2, 0);
    await stocked('seuil', 3, 3);
    await stocked('ok', 4, 3);

    final products = await db.query('products', where: 'deleted_at IS NULL');
    final expected = products.map(Product.fromMap).where((p) => p.isLowStock).length;
    final data = await datasource.get(now: now);
    expect(data.lowStockCount, 3);
    expect(data.lowStockCount, expected);
  });

  test('dernières ventes : le client est chargé avec la vente', () async {
    await db.insert('clients', {'id': 'c1', 'name': 'Awa', 'created_at': DateTime(2026, 1).toIso8601String()});
    await db.insert('sales', {
      'id': 'cr', 'type': 'credit', 'status': 'deferred', 'total': 4000, 'client_id': 'c1',
      'created_at': DateTime(2026, 11, 15, 9).toIso8601String(),
    });
    await sale('s1', at: DateTime(2026, 11, 15, 10), total: 1000);

    final recent = (await datasource.get(now: now)).recentSales;
    expect(recent.map((s) => (s.id, s.client?.name)), [('s1', null), ('cr', 'Awa')]);
  });

  test('dernières ventes : lignes et paiements chargés pour la fenêtre de détail', () async {
    await sale('s1', at: DateTime(2026, 11, 15, 10), total: 3000);
    await item('i1', 's1', 'p1', 3, name: 'Riz 5 kg');
    await db.insert('payments', {
      'id': 'pay1', 'sale_id': 's1', 'amount': 3000, 'payment_method': 'cash',
      'created_at': DateTime(2026, 11, 15, 10).toIso8601String(),
    });

    final recent = (await datasource.get(now: now)).recentSales.single;
    expect(recent.items!.map((i) => (i.productName, i.quantity)), [('Riz 5 kg', 3)]);
    expect(recent.payments!.map((p) => p.amount), [3000]);
  });

  test('états : clients, crédits en attente et stock faible ne dépendent pas de la journée', () async {
    await db.insert('clients', {'id': 'c1', 'name': 'Awa', 'created_at': DateTime(2026, 1).toIso8601String()});
    await db.insert('sales', {
      'id': 'cr', 'type': 'credit', 'status': 'deferred', 'total': 4000, 'client_id': 'c1',
      'created_at': DateTime(2026, 10, 1).toIso8601String(),
    });

    final data = await datasource.get(now: now);
    expect(data.clientsCount, 1);
    expect(data.creditsCount, 1);
    expect(data.creditsAmount, 4000);
  });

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
