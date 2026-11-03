import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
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

  // Dates au format enregistré par l'application (`toIso8601String`).
  Future<void> sale(String id, {String type = 'sale', DateTime? createdAt}) => db.insert('sales', {
    'id': id, 'type': type, 'status': 'completed', 'total': 0,
    'created_at': (createdAt ?? DateTime(2026, 10, 2, 10)).toIso8601String(),
  });

  Future<void> saleItem(
    String id,
    String saleId,
    String productId,
    int quantity, {
    String? name,
    int unitPrice = 1000,
    int reduction = 0,
  }) => db.insert('sale_items', {
    'id': id, 'sale_id': saleId, 'product_id': productId, 'product_name': name ?? 'Produit $productId',
    'quantity': quantity, 'unit_price': unitPrice, 'reduction': reduction,
  });

  Future<void> saleWithTotal(String id, int total, {String type = 'sale'}) => db.insert('sales', {
    'id': id, 'type': type, 'status': 'completed', 'total': total,
    'created_at': DateTime(2026, 10, 2, 10).toIso8601String(),
  });

  group('getSalesByProduct', () {
    test('regroupe par article : un article renommé reste une seule ligne, sous son nom actuel', () async {
      await sale('s1');
      await saleItem('i1', 's1', 'p1', 2, name: 'Ancien nom');
      await saleItem('i2', 's1', 'p1', 3);

      final stats = await datasource.getSalesByProduct();
      expect(stats.map((s) => (s.productId, s.productName, s.quantitySold)), [('p1', 'Produit p1', 5)]);
    });

    test('deux articles homonymes ne sont pas additionnés', () async {
      await db.update('products', {'name': 'Riz'});
      await sale('s1');
      await saleItem('i1', 's1', 'p1', 2);
      await saleItem('i2', 's1', 'p2', 1);

      final stats = await datasource.getSalesByProduct();
      expect(stats.map((s) => (s.productId, s.quantitySold)), [('p1', 2), ('p2', 1)]);
    });

    test("un article supprimé n'est plus classé", () async {
      await db.update('products', {'deleted_at': '2026-10-03T00:00:00'}, where: 'id = ?', whereArgs: ['p2']);
      await sale('s1');
      await saleItem('i1', 's1', 'p1', 1);
      await saleItem('i2', 's1', 'p2', 4);

      final stats = await datasource.getSalesByProduct();
      expect(stats.map((s) => s.productId), ['p1']);
    });

    test('moins vendus : un article jamais vendu arrive en tête, à 0', () async {
      await sale('s1');
      await saleItem('i1', 's1', 'p1', 2);

      final stats = await datasource.getSalesByProduct(ascending: true);
      expect(stats.map((s) => (s.productId, s.quantitySold)), [('p2', 0), ('p1', 2)]);
    });

    test('plus vendus : un article jamais vendu n\'apparaît pas', () async {
      await sale('s1');
      await saleItem('i1', 's1', 'p1', 2);

      final stats = await datasource.getSalesByProduct();
      expect(stats.map((s) => s.productId), ['p1']);
    });

    test('les remboursements sont déduits : vendu 10, remboursé 10 → 0, hors des plus vendus', () async {
      await sale('s1');
      await saleItem('i1', 's1', 'p1', 10);
      await sale('r1', type: 'refund');
      await saleItem('i2', 'r1', 'p1', 10);
      await sale('s2', type: 'credit');
      await saleItem('i3', 's2', 'p2', 3);
      await sale('r2', type: 'refund');
      await saleItem('i4', 'r2', 'p2', 1);

      final best = await datasource.getSalesByProduct();
      expect(best.map((s) => (s.productId, s.quantitySold)), [('p2', 2)]);
      final worst = await datasource.getSalesByProduct(ascending: true);
      expect(worst.map((s) => (s.productId, s.quantitySold)), [('p1', 0), ('p2', 2)]);
    });

    test("chiffre d'affaires : remise de ligne déduite, remise globale répartie au prorata", () async {
      // Sous-totaux : p1 = 3 × 1000 − 0 = 3000, p2 = 1 × 2000 − 1000 = 1000 ; remise globale 400
      // → total 3600 : p1 reçoit 3/4 de la remise (2700), p2 1/4 (900).
      await saleWithTotal('s1', 3600);
      await saleItem('i1', 's1', 'p1', 3);
      await saleItem('i2', 's1', 'p2', 1, unitPrice: 2000, reduction: 1000);

      final stats = await datasource.getSalesByProduct(sort: ProductSalesSort.revenue);
      expect(stats.map((s) => (s.productId, s.revenue)), [('p1', 2700), ('p2', 900)]);
      expect(stats.fold(0, (sum, s) => sum + s.revenue), 3600);
    });

    test("chiffre d'affaires : les remboursements sont déduits", () async {
      await saleWithTotal('s1', 5000);
      await saleItem('i1', 's1', 'p1', 5);
      await saleWithTotal('r1', 2000, type: 'refund');
      await saleItem('i2', 'r1', 'p1', 2);

      final stats = await datasource.getSalesByProduct(sort: ProductSalesSort.revenue);
      expect(stats.map((s) => (s.productId, s.quantitySold, s.revenue)), [('p1', 3, 3000)]);
    });

    test("classement par chiffre d'affaires et non par quantité", () async {
      await saleWithTotal('s1', 5000);
      await saleItem('i1', 's1', 'p1', 5);
      await saleWithTotal('s2', 8000);
      await saleItem('i2', 's2', 'p2', 1, unitPrice: 8000);

      final byRevenue = await datasource.getSalesByProduct(sort: ProductSalesSort.revenue);
      expect(byRevenue.map((s) => s.productId), ['p2', 'p1']);
      final byQuantity = await datasource.getSalesByProduct();
      expect(byQuantity.map((s) => s.productId), ['p1', 'p2']);
    });

    test('seules les ventes de la période comptent (début inclus, fin exclue)', () async {
      await sale('s1', createdAt: DateTime(2026, 9, 30, 23, 59));
      await saleItem('i1', 's1', 'p1', 5);
      await sale('s2', createdAt: DateTime(2026, 10));
      await saleItem('i2', 's2', 'p2', 2);
      await sale('s3', createdAt: DateTime(2026, 11));
      await saleItem('i3', 's3', 'p2', 7);

      final stats = await datasource.getSalesByProduct(from: DateTime(2026, 10), to: DateTime(2026, 11), ascending: true);
      expect(stats.map((s) => (s.productId, s.quantitySold)), [('p1', 0), ('p2', 2)]);
    });
  });

  group('getLowMovementProducts', () {
    // p1 et p2 (setUp) sont créés le 2026-10-01 : moins de 30 jours avant [now], donc jamais signalés.
    final now = DateTime(2026, 10, 20, 12);

    Future<void> oldProduct(String id, {int quantity = 5}) => db.insert('products', {
      'id': id, 'name': 'Produit $id', 'price': 1000, 'quantity': quantity,
      'created_at': DateTime(2026, 9, 1).toIso8601String(),
    });

    Future<void> movementAt(String id, String productId, DateTime at) => db.insert('movements', {
      'id': id, 'product_id': productId, 'type': 'stock_out', 'quantity': 1, 'created_at': at.toIso8601String(),
    });

    test('un article ancien avec moins de 3 mouvements sur 30 jours est signalé', () async {
      await oldProduct('a');
      await movementAt('ma1', 'a', DateTime(2026, 10, 10));
      await oldProduct('b');
      for (var i = 0; i < 3; i++) {
        await movementAt('mb$i', 'b', DateTime(2026, 10, 10 + i));
      }

      final products = await datasource.getLowMovementProducts(now: now);
      expect(products.map((p) => p.id), ['a']);
    });

    test('un article créé il y a moins de 30 jours n\'est pas signalé', () async {
      await db.insert('products', {
        'id': 'new', 'name': 'Nouveau', 'price': 1000, 'quantity': 5,
        'created_at': DateTime(2026, 10, 18).toIso8601String(),
      });
      expect(await datasource.getLowMovementProducts(now: now), isEmpty);
    });

    test('limite en heure locale : un mouvement juste après la limite compte', () async {
      await oldProduct('a');
      final since = now.subtract(const Duration(days: 30));
      for (var i = 0; i < 3; i++) {
        await movementAt('ma$i', 'a', since.add(Duration(minutes: i + 1)));
      }
      await movementAt('old', 'a', since.subtract(const Duration(minutes: 1)));

      expect(await datasource.getLowMovementProducts(now: now), isEmpty);
    });

    test('un article sans stock n\'est pas signalé', () async {
      await oldProduct('a', quantity: 0);
      expect(await datasource.getLowMovementProducts(now: now), isEmpty);
    });
  });

  // Le repository refuse la suppression d'un produit qui a des mouvements : pas de mouvement orphelin.
  test('hasMovements : vrai seulement pour un produit qui a des mouvements', () async {
    await product('p3');
    expect(await datasource.hasMovements('p1'), isTrue);
    expect(await datasource.hasMovements('p3'), isFalse);
  });
}
