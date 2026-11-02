import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/sale/data/datasource/sale_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late SaleLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = SaleLocalDatasource(db);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Sale refund(String id, {PaymentMethod? method}) => Sale(
    id: id,
    type: SaleType.refund,
    status: SaleStatus.completed,
    total: 1500,
    createdAt: DateTime(2026, 10, 1, 12),
    paymentMethod: method,
  );

  Future<String?> refundExpenseMethod(String saleId) async =>
      (await db.query('expenses', where: 'sale_id = ?', whereArgs: [saleId])).single['payment_method'] as String?;

  test('un remboursement enregistre son mode de paiement sur la dépense', () async {
    await datasource.create(refund('r1', method: PaymentMethod.wave));
    expect(await refundExpenseMethod('r1'), 'wave');
  });

  test('un remboursement sans mode de paiement est en espèces', () async {
    await datasource.create(refund('r2'));
    expect(await refundExpenseMethod('r2'), 'cash');
  });

  test('les mouvements de stock d\'une vente et d\'un remboursement portent leur source', () async {
    SaleItem item(String saleId) => SaleItem(
      id: '$saleId-i', saleId: saleId, productId: 'p1', productName: 'Riz', quantity: 1, unitPrice: 4500,
    );
    await datasource.create(
      Sale(id: 'v1', type: SaleType.sale, status: SaleStatus.completed, total: 4500,
          createdAt: DateTime(2026, 10, 13), paymentMethod: PaymentMethod.cash, items: [item('v1')]),
    );
    await datasource.create(refund('r4').copyWith(items: [item('r4')]));

    final sources = {for (final r in await db.query('movements')) r['reason']: r['source']};
    expect(sources, {'vente #v1': 'sale', 'remboursement #r4': 'refund'});
  });

  test('la vente enregistre son mode de paiement', () async {
    await datasource.create(refund('r3', method: PaymentMethod.card));
    expect((await datasource.getAll()).single.paymentMethod, PaymentMethod.card);
  });

  test('getAll ne retourne que les ventes de la période, avec leurs lignes', () async {
    SaleItem item(String saleId) => SaleItem(
      id: '$saleId-i', saleId: saleId, productId: 'p1', productName: 'Riz', quantity: 1, unitPrice: 4500,
    );
    Sale sale(String id, DateTime at) => Sale(id: id, type: SaleType.sale, status: SaleStatus.completed,
        total: 4500, createdAt: at, paymentMethod: PaymentMethod.cash, items: [item(id)]);
    await datasource.create(sale('octobre', DateTime(2026, 10, 31, 23)));
    await datasource.create(sale('novembre', DateTime(2026, 11, 1, 8)));

    final sales = await datasource.getAll(from: DateTime(2026, 11), to: DateTime(2026, 12));

    expect(sales.map((s) => s.id), ['novembre']);
    expect(sales.single.items!.single.productName, 'Riz');
    expect(sales.single.payments!.single.amount, 4500);
  });

  test('getAll supporte plus de ventes que le plafond de variables de SQLite', () async {
    final batch = db.batch();
    for (var i = 0; i < 40000; i++) {
      batch.insert('sales', {
        'id': 's$i', 'type': 'sale', 'status': 'completed', 'total': 100,
        'created_at': DateTime(2026, 11, 1).toIso8601String(),
      });
    }
    await batch.commit(noResult: true);

    expect((await datasource.getAll()).length, 40000);
  });

  test('la vente conserve son auteur', () async {
    await datasource.create(refund('r5').copyWith(userId: '7', userName: 'Awa'));

    final sale = (await datasource.getAll()).single;
    expect((sale.userId, sale.userName), ('7', 'Awa'));
  });
}
