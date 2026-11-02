import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/datasource/closure_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late ClosureLocalDatasource datasource;

  Future<void> setServiceStart(DateTime at) => db.update(
    'app_settings',
    {'value': at.toIso8601String()},
    where: 'key = ?',
    whereArgs: [LocalDatabaseService.closureServiceStartKey],
  );

  Future<void> sale(String id, String type, int total, DateTime at) => db.insert('sales', {
    'id': id,
    'type': type,
    'status': 'completed',
    'total': total,
    'created_at': at.toIso8601String(),
  });

  Future<void> payment(String saleId, int amount, String method, DateTime at) => db.insert('payments', {
    'id': '$saleId-$method',
    'sale_id': saleId,
    'amount': amount,
    'payment_method': method,
    'created_at': at.toIso8601String(),
  });

  /// Vente encaissée en une fois.
  Future<void> paidSale(String id, int amount, String method, DateTime at) async {
    await sale(id, 'sale', amount, at);
    await payment(id, amount, method, at);
  }

  Future<void> expense(String id, int amount, DateTime at, {String? saleId, String method = 'cash'}) =>
      db.insert('expenses', {
        'id': id,
        'amount': amount,
        'category': 'Divers',
        'created_at': at.toIso8601String(),
        'sale_id': ?saleId,
        'payment_method': method,
      });

  Future<CashierClosure> close(DateTime now, {String shopId = 's1', int counted = 0, String? comment}) =>
      datasource.close(
        shopId: shopId,
        shopName: 'Boutique $shopId',
        counted: counted,
        comment: comment,
        userId: 'u1',
        userName: 'Awa',
        now: now,
      );

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = ClosureLocalDatasource(db, CashierLocalDatasource(db));
    await setServiceStart(DateTime(2026, 10, 1));
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  group('mise en service', () {
    test('serviceStart lit l\'instant enregistré', () async {
      expect(await datasource.serviceStart(), DateTime(2026, 10, 1));
    });

    test('sans clôture, la caisse en cours part de la mise en service', () async {
      expect(await datasource.currentStart('s1'), DateTime(2026, 10, 1));
    });
  });

  group('numérotation par boutique', () {
    test('deux clôtures → 1 et 2 ; une autre boutique repart à 1', () async {
      final first = await close(DateTime(2026, 10, 1, 12));
      final second = await close(DateTime(2026, 10, 1, 18));
      final other = await close(DateTime(2026, 10, 1, 19), shopId: 's2');

      expect(first.number, 1);
      expect(second.number, 2);
      expect(other.number, 1);
    });

    test('un même numéro ne peut pas être enregistré deux fois pour une boutique', () async {
      final closure = await close(DateTime(2026, 10, 1, 12));
      final duplicate = {...closure.toMap(), 'id': 'autre-id'};

      await expectLater(db.insert('cashier_closures', duplicate), throwsA(isA<DatabaseException>()));
    });

    test('des clôtures successives ont toutes un numéro distinct', () async {
      final numbers = <int>[];
      for (var hour = 9; hour < 14; hour++) {
        numbers.add((await close(DateTime(2026, 10, 1, hour))).number);
      }
      expect(numbers, [1, 2, 3, 4, 5]);
    });
  });

  test('une vente après la clôture va dans la caisse suivante', () async {
    await paidSale('v10', 1000, 'cash', DateTime(2026, 10, 1, 10));
    final closure = await close(DateTime(2026, 10, 1, 12));
    await paidSale('v12', 2000, 'cash', DateTime(2026, 10, 1, 12));
    await paidSale('v14', 4000, 'wave', DateTime(2026, 10, 1, 14));

    expect(closure.payment, 1000);
    final start = await datasource.currentStart('s1');
    expect(start, DateTime(2026, 10, 1, 12));
    final summary = await datasource.summarize(start, DateTime(2026, 10, 1, 15));
    expect(summary.payment, 6000);
  });

  test('instantané', () async {
    await paidSale('v1', 5000, 'cash', DateTime(2026, 10, 1, 9));
    await paidSale('v2', 2000, 'wave', DateTime(2026, 10, 1, 10));
    await expense('d1', 1000, DateTime(2026, 10, 1, 11));
    await sale('r1', 'refund', 500, DateTime(2026, 10, 1, 12));
    await expense('d-r1', 500, DateTime(2026, 10, 1, 12), saleId: 'r1');

    final closure = await datasource.close(
      shopId: 's1',
      shopName: 'Boutique s1',
      counted: 3000,
      reason: ClosureReason.changeError,
      comment: 'Monnaie mal rendue',
      userId: 'u1',
      userName: 'Awa',
      now: DateTime(2026, 10, 1, 18),
    );

    expect(closure.periodStart, DateTime(2026, 10, 1));
    expect(closure.periodEnd, DateTime(2026, 10, 1, 18));
    expect(closure.createdAt, DateTime(2026, 10, 1, 18));
    expect(closure.expected, 3500);
    expect(closure.counted, 3000);
    expect(closure.gap, -500);
    expect(closure.paymentsByMethod, {PaymentMethod.cash: 5000, PaymentMethod.wave: 2000});
    expect(closure.expense, 1000);
    expect(closure.refund, 500);
    expect(closure.cashExpense, 1000);
    expect(closure.cashRefund, 500);
    expect(closure.salesCount, 2);
    expect(closure.expensesCount, 1);
    expect(closure.reason, ClosureReason.changeError);
    expect(closure.comment, 'Monnaie mal rendue');
    expect(closure.shopName, 'Boutique s1');
    expect(closure.userName, 'Awa');

    // Ce qui est renvoyé est ce qui est enregistré.
    expect(await datasource.getClosures('s1'), [closure]);
  });

  test('un commentaire vide est enregistré comme absent', () async {
    final closure = await close(DateTime(2026, 10, 1, 12), comment: '   ');
    expect(closure.comment, isNull);
    expect((await datasource.getClosures('s1')).single.comment, isNull);
  });

  test('une dépense supprimée avant validation n\'est pas comptée', () async {
    await paidSale('v1', 5000, 'cash', DateTime(2026, 10, 1, 9));
    await expense('d1', 1000, DateTime(2026, 10, 1, 10));
    await db.update('expenses', {'deleted_at': DateTime(2026, 10, 1, 11).toIso8601String()}, where: "id = 'd1'");

    final closure = await close(DateTime(2026, 10, 1, 12), counted: 5000);

    expect(closure.expense, 0);
    expect(closure.expensesCount, 0);
    expect(closure.expected, 5000);
    expect(closure.gap, 0);
  });

  group('caisse en attente', () {
    final now = DateTime(2026, 10, 2, 9);

    test('rien → faux', () async {
      expect(await datasource.hasPending('s1', now), isFalse);
    });

    test('opération d\'aujourd\'hui seulement → faux', () async {
      await paidSale('v1', 1000, 'cash', DateTime(2026, 10, 2, 8));
      expect(await datasource.hasPending('s1', now), isFalse);
    });

    test('vente d\'hier → vrai', () async {
      await sale('v1', 'credit', 1000, DateTime(2026, 10, 1, 15));
      expect(await datasource.hasPending('s1', now), isTrue);
    });

    test('paiement d\'hier → vrai', () async {
      await sale('v1', 'credit', 1000, DateTime(2026, 9, 30, 15));
      await payment('v1', 1000, 'cash', DateTime(2026, 10, 1, 15));
      expect(await datasource.hasPending('s1', now), isTrue);
    });

    test('dépense d\'hier → vrai ; supprimée → faux', () async {
      await expense('d1', 1000, DateTime(2026, 10, 1, 15));
      expect(await datasource.hasPending('s1', now), isTrue);

      await db.update('expenses', {'deleted_at': now.toIso8601String()}, where: "id = 'd1'");
      expect(await datasource.hasPending('s1', now), isFalse);
    });

    test('opération d\'hier antérieure à la mise en service → faux', () async {
      await setServiceStart(DateTime(2026, 10, 1, 16));
      await paidSale('v1', 1000, 'cash', DateTime(2026, 10, 1, 15));
      expect(await datasource.hasPending('s1', now), isFalse);
    });

    test('opération d\'hier puis clôture → faux', () async {
      await paidSale('v1', 1000, 'cash', DateTime(2026, 10, 1, 15));
      await close(DateTime(2026, 10, 2, 8));
      expect(await datasource.hasPending('s1', now), isFalse);
    });
  });

  test('getClosures filtre sur period_end, plus récentes d\'abord', () async {
    final first = await close(DateTime(2026, 10, 1, 20));
    final second = await close(DateTime(2026, 10, 2, 20));
    final third = await close(DateTime(2026, 10, 3, 20));
    await close(DateTime(2026, 10, 2, 21), shopId: 's2');

    expect(await datasource.getClosures('s1'), [third, second, first]);
    expect(await datasource.getClosures('s1', from: DateTime(2026, 10, 2), to: DateTime(2026, 10, 3)), [second]);
    expect(await datasource.getClosures('s1', from: DateTime(2026, 10, 2, 20)), [third, second]);
    expect(await datasource.getClosures('s1', to: DateTime(2026, 10, 2, 20)), [first]);
  });
}
