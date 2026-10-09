import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late CashierLocalDatasource datasource;

  Future<void> sale(String id, String type, int total, String at) => db.insert('sales', {
    'id': id, 'type': type, 'status': 'completed', 'total': total, 'created_at': at,
  });

  Future<void> payment(String saleId, int amount, String method, String at) => db.insert('payments', {
    'id': '$saleId-$method-$at', 'sale_id': saleId, 'amount': amount, 'payment_method': method, 'created_at': at,
  });

  Future<void> expense(String id, int amount, String at, {String? saleId, String? method}) =>
      db.insert('expenses', {
        'id': id, 'amount': amount, 'category': 'Divers', 'created_at': at, 'sale_id': ?saleId,
        'payment_method': ?method,
      });

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = CashierLocalDatasource(db);

    // 1er octobre : 10 000 en espèces, 4 000 en Wave, 3 000 de dépense, 1 500 remboursés.
    await sale('v1', 'sale', 10000, '2026-10-01T09:00:00');
    await payment('v1', 10000, 'cash', '2026-10-01T09:00:00');
    await sale('v2', 'sale', 4000, '2026-10-01T10:00:00');
    await payment('v2', 4000, 'wave', '2026-10-01T10:00:00');
    await expense('d1', 3000, '2026-10-01T11:00:00');
    await sale('r1', 'refund', 1500, '2026-10-01T12:00:00');
    await expense('d-r1', 1500, '2026-10-01T12:00:00', saleId: 'r1');

    // 15 septembre : 2 000 en carte.
    await sale('v3', 'sale', 2000, '2026-09-15T09:00:00');
    await payment('v3', 2000, 'card', '2026-09-15T09:00:00');
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('regroupe par jour, du plus récent au plus ancien', () async {
    final entries = await datasource.getAll();
    expect(entries.map((e) => e.id), ['2026-10-01', '2026-09-15']);
  });

  test('sépare encaissements, dépenses et remboursements', () async {
    final day = (await datasource.getAll()).first;
    expect(day.payment, 14000);
    expect(day.expense, 3000);
    expect(day.refund, 1500);
    expect(day.net, 9500);
  });

  test('ventile les encaissements par mode de paiement', () async {
    final day = (await datasource.getAll()).first;
    expect(day.paymentsByMethod, {PaymentMethod.cash: 10000, PaymentMethod.wave: 4000});
  });

  test('calcule les espèces attendues en caisse', () async {
    final day = (await datasource.getAll()).first;
    // 10 000 encaissés en espèces − 3 000 de dépense − 1 500 remboursés.
    expect(day.cashBalance, 5500);
  });

  test('les dépenses et remboursements hors espèces ne sortent pas du tiroir', () async {
    await expense('d2', 2000, '2026-10-01T13:00:00', method: 'wave');
    await sale('r2', 'refund', 800, '2026-10-01T14:00:00');
    await expense('d-r2', 800, '2026-10-01T14:00:00', saleId: 'r2', method: 'card');

    final day = (await datasource.getAll()).first;
    expect(day.expense, 5000);
    expect(day.refund, 2300);
    // Le net compte toutes les sorties ; le tiroir seulement celles en espèces.
    expect(day.net, 6700);
    expect(day.cashBalance, 5500);
  });

  test('filtre la période en SQL', () async {
    final entries = await datasource.getAll(from: DateTime(2026, 10, 1), to: DateTime(2026, 10, 2));
    expect(entries.map((e) => e.id), ['2026-10-01']);
    expect(entries.single.saleItems.map((s) => s.id), unorderedEquals(['v1', 'v2']));
    expect(entries.single.refundItems.map((s) => s.id), ['r1']);
  });
}
