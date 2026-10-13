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
}
