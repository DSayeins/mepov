import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

/// Clôtures de caisse : caisse en cours, détection de caisse en attente, enregistrement.
/// Les dates sont stockées en ISO 8601 local et comparées en texte ; bornes : début inclus, fin exclue.
class ClosureLocalDatasource {
  const ClosureLocalDatasource(this._db, this._cashier);

  final Database _db;
  final CashierLocalDatasource _cashier;

  /// Instant de mise en service : les opérations antérieures ne sont jamais clôturées.
  Future<DateTime> serviceStart() => _serviceStart(_db);

  /// Début de la caisse en cours : fin de la dernière clôture de la boutique, sinon mise en service.
  Future<DateTime> currentStart(String shopId) => _currentStart(_db, shopId);

  /// Totaux de la période [from] (inclus) – [to] (exclu), en une seule entrée.
  Future<CashierEntry> summarize(DateTime from, DateTime to) => _summarize(_db, from, to);

  /// Vrai si la caisse en cours contient une opération (vente, paiement ou dépense non supprimée)
  /// antérieure au jour de [now].
  Future<bool> hasPending(String shopId, DateTime now) async {
    final from = (await currentStart(shopId)).toIso8601String();
    final to = DateTime(now.year, now.month, now.day).toIso8601String();
    final rows = await _db.rawQuery(
      'SELECT EXISTS (SELECT 1 FROM sales WHERE created_at >= ? AND created_at < ?) '
      'OR EXISTS (SELECT 1 FROM payments WHERE created_at >= ? AND created_at < ?) '
      'OR EXISTS (SELECT 1 FROM expenses WHERE deleted_at IS NULL AND created_at >= ? AND created_at < ?) '
      'AS pending',
      [from, to, from, to, from, to],
    );
    return rows.first['pending'] == 1;
  }

  /// Valide la clôture de la caisse en cours de la boutique, jusqu'à [now] (exclu) :
  /// numéro suivant, instantané des totaux et insertion dans une même transaction.
  Future<CashierClosure> close({
    required String shopId,
    required String shopName,
    required int counted,
    ClosureReason? reason,
    String? comment,
    required String userId,
    required String userName,
    required DateTime now,
  }) => _db.transaction((txn) async {
    final numberRows = await txn.rawQuery(
      'SELECT COALESCE(MAX(number), 0) + 1 AS next FROM cashier_closures WHERE shop_id = ?',
      [shopId],
    );
    final start = await _currentStart(txn, shopId);
    final summary = await _summarize(txn, start, now);
    final expected = summary.cashBalance;
    final trimmedComment = comment?.trim();

    final closure = CashierClosure(
      id: const Uuid().v4(),
      number: numberRows.first['next']! as int,
      shopId: shopId,
      shopName: shopName,
      periodStart: start,
      periodEnd: now,
      paymentsByMethod: summary.paymentsByMethod,
      expense: summary.expense,
      refund: summary.refund,
      cashExpense: summary.cashExpense,
      cashRefund: summary.cashRefund,
      salesCount: summary.saleItems.length,
      expensesCount: summary.expenseItems.length,
      expected: expected,
      counted: counted,
      gap: counted - expected,
      reason: reason,
      comment: trimmedComment == null || trimmedComment.isEmpty ? null : trimmedComment,
      userId: userId,
      userName: userName,
      createdAt: now,
    );
    await txn.insert('cashier_closures', closure.toMap());
    return closure;
  });

  /// Clôtures de la boutique dont la fin de période est dans [from] (inclus) – [to] (exclu),
  /// les plus récentes d'abord ; sans borne, toutes.
  Future<List<CashierClosure>> getClosures(String shopId, {DateTime? from, DateTime? to}) async {
    final rows = await _db.query(
      'cashier_closures',
      where: ['shop_id = ?', if (from != null) 'period_end >= ?', if (to != null) 'period_end < ?'].join(' AND '),
      whereArgs: [shopId, ?from?.toIso8601String(), ?to?.toIso8601String()],
      orderBy: 'period_end DESC',
    );
    return rows.map(CashierClosure.fromMap).toList();
  }

  Future<DateTime> _serviceStart(DatabaseExecutor executor) async {
    final rows = await executor.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [LocalDatabaseService.closureServiceStartKey],
    );
    return DateTime.parse(rows.first['value']! as String);
  }

  Future<DateTime> _currentStart(DatabaseExecutor executor, String shopId) async {
    final rows = await executor.rawQuery('SELECT MAX(period_end) AS last FROM cashier_closures WHERE shop_id = ?', [
      shopId,
    ]);
    final last = rows.first['last'] as String?;
    return last == null ? _serviceStart(executor) : DateTime.parse(last);
  }

  Future<CashierEntry> _summarize(DatabaseExecutor executor, DateTime from, DateTime to) async => CashierEntry.combine(
    id: from.toIso8601String(),
    createdAt: from,
    days: await _cashier.getAll(from: from, to: to, executor: executor),
  );
}
