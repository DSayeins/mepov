import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/payment/data/datasource/payment_local_datasource.dart';
import 'package:mepov/features/payment/domain/models/payment_allocation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late PaymentLocalDatasource datasource;
  final at = DateTime(2026, 10, 1, 12);

  Future<void> insertSale(String id, int total, {String clientId = 'awa', String status = 'deferred', required String createdAt}) =>
      db.insert('sales', {
        'id': id,
        'type': 'credit',
        'status': status,
        'total': total,
        'client_id': clientId,
        'created_at': createdAt,
      });

  Future<Map<String, int>> paidBySale() async {
    final rows = await db.rawQuery('SELECT sale_id, SUM(amount) AS paid FROM payments GROUP BY sale_id');
    return {for (final r in rows) r['sale_id'] as String: (r['paid'] as num).toInt()};
  }

  Future<String> statusOf(String saleId) async =>
      (await db.query('sales', columns: ['status'], where: 'id = ?', whereArgs: [saleId])).single['status'] as String;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = PaymentLocalDatasource(db);
    await insertSale('recente', 3000, createdAt: '2026-09-20T10:00:00');
    await insertSale('ancienne', 5000, createdAt: '2026-09-01T10:00:00');
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('règle les ventes les plus anciennes d\'abord et solde celles qui sont couvertes', () async {
    await datasource.payCredit(clientId: 'awa', amount: 6000, method: PaymentMethod.cash, at: at);

    expect(await paidBySale(), {'ancienne': 5000, 'recente': 1000});
    expect(await statusOf('ancienne'), 'completed');
    expect(await statusOf('recente'), 'deferred');
  });

  test('tient compte des paiements déjà enregistrés en base', () async {
    await db.insert('payments', {
      'id': 'deja', 'sale_id': 'ancienne', 'amount': 4000, 'payment_method': 'cash', 'created_at': '2026-09-05T10:00:00',
    });

    await datasource.payCredit(clientId: 'awa', amount: 4000, method: PaymentMethod.wave, at: at);

    expect(await paidBySale(), {'ancienne': 5000, 'recente': 3000});
    expect(await statusOf('ancienne'), 'completed');
    expect(await statusOf('recente'), 'completed');
  });

  test('refuse un surpaiement sans rien écrire', () async {
    await expectLater(
      datasource.payCredit(clientId: 'awa', amount: 8001, method: PaymentMethod.cash, at: at),
      throwsA(isA<OverpaymentException>()),
    );
    expect(await paidBySale(), isEmpty);
    expect(await statusOf('ancienne'), 'deferred');
  });

  test('ignore les ventes des autres clients et les ventes déjà soldées', () async {
    await insertSale('autre-client', 9000, clientId: 'moussa', createdAt: '2026-08-01T10:00:00');
    await insertSale('soldee', 9000, status: 'completed', createdAt: '2026-08-01T10:00:00');

    await datasource.payCredit(clientId: 'awa', amount: 2000, method: PaymentMethod.card, at: at);

    expect(await paidBySale(), {'ancienne': 2000});
  });

  test('enregistre le mode de paiement et la date', () async {
    await datasource.payCredit(clientId: 'awa', amount: 1000, method: PaymentMethod.nita, at: at);

    final payment = (await db.query('payments')).single;
    expect(payment['payment_method'], 'nita');
    expect(payment['created_at'], at.toIso8601String());
  });
}
