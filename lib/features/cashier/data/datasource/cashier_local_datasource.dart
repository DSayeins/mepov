import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class CashierLocalDatasource {
  const CashierLocalDatasource(this._db);

  final Database _db;

  /// Opérations de caisse regroupées par jour, du plus récent au plus ancien.
  /// [from] inclus, [to] exclu ; sans borne, tout l'historique est chargé.
  /// [executor] : transaction en cours, le cas échéant (sinon la base).
  Future<List<CashierEntry>> getAll({DateTime? from, DateTime? to, DatabaseExecutor? executor}) async {
    final period = _Period(from, to, executor ?? _db);

    final paymentsByDay = await _paymentsByDay(period);
    final expensesByDay = await _sumByDay('expenses', 'sale_id IS NULL', period);
    final refundsByDay = await _sumByDay('expenses', 'sale_id IS NOT NULL', period);
    final cashExpensesByDay = await _sumByDay('expenses', "sale_id IS NULL AND payment_method = 'cash'", period);
    final cashRefundsByDay = await _sumByDay('expenses', "sale_id IS NOT NULL AND payment_method = 'cash'", period);

    final salesByDay = await _salesByDay("type IN ('sale', 'credit')", period);
    final refundSalesByDay = await _salesByDay("type = 'refund'", period);
    final expenseItemsByDay = await _expenseItemsByDay(period);

    final days = <String>{
      ...paymentsByDay.keys,
      ...expensesByDay.keys,
      ...refundsByDay.keys,
      ...salesByDay.keys,
      ...refundSalesByDay.keys,
    }.toList()..sort((a, b) => b.compareTo(a));

    return days
        .map(
          (day) => CashierEntry(
            id: day,
            createdAt: DateTime.parse(day),
            paymentsByMethod: paymentsByDay[day] ?? const {},
            expense: expensesByDay[day] ?? 0,
            refund: refundsByDay[day] ?? 0,
            cashExpense: cashExpensesByDay[day] ?? 0,
            cashRefund: cashRefundsByDay[day] ?? 0,
            saleItems: salesByDay[day] ?? [],
            expenseItems: expenseItemsByDay[day] ?? [],
            refundItems: refundSalesByDay[day] ?? [],
          ),
        )
        .toList();
  }

  Future<Map<String, Map<PaymentMethod, int>>> _paymentsByDay(_Period period) async {
    final rows = await period.db.rawQuery(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, payment_method, SUM(amount) AS total "
      'FROM payments WHERE ${period.sql} GROUP BY day, payment_method',
      period.args,
    );
    final result = <String, Map<PaymentMethod, int>>{};
    for (final r in rows) {
      result.putIfAbsent(r['day'] as String, () => {})[PaymentMethod.fromDb(r['payment_method'] as String)] =
          (r['total'] as num).toInt();
    }
    return result;
  }

  /// Les dépenses supprimées (`deleted_at`) ne comptent pas.
  Future<Map<String, int>> _sumByDay(String table, String where, _Period period) async {
    final rows = await period.db.rawQuery(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(amount) AS total "
      'FROM $table WHERE $where AND deleted_at IS NULL AND ${period.sql} GROUP BY day',
      period.args,
    );
    return {for (final r in rows) r['day'] as String: (r['total'] as num).toInt()};
  }

  Future<Map<String, List<Sale>>> _salesByDay(String where, _Period period) async {
    final filter = '$where AND ${period.sql}';
    final rows = await period.db.rawQuery('SELECT * FROM sales WHERE $filter ORDER BY created_at DESC', period.args);
    if (rows.isEmpty) return {};

    final itemRows = await period.db.rawQuery(
      'SELECT * FROM sale_items WHERE sale_id IN (SELECT id FROM sales WHERE $filter)',
      period.args,
    );
    final itemsBySaleId = <String, List<SaleItem>>{};
    for (final row in itemRows) {
      itemsBySaleId.putIfAbsent(row['sale_id'] as String, () => []).add(SaleItem.fromMap(row));
    }

    final result = <String, List<Sale>>{};
    for (final row in rows) {
      final sale = Sale.fromMap(row);
      final day = (row['created_at'] as String).substring(0, 10);
      result.putIfAbsent(day, () => []).add(sale.copyWith(items: itemsBySaleId[sale.id] ?? []));
    }
    return result;
  }

  Future<Map<String, List<Expense>>> _expenseItemsByDay(_Period period) async {
    final rows = await period.db.rawQuery(
      'SELECT * FROM expenses WHERE sale_id IS NULL AND deleted_at IS NULL AND ${period.sql} ORDER BY created_at DESC',
      period.args,
    );
    final result = <String, List<Expense>>{};
    for (final row in rows) {
      final day = (row['created_at'] as String).substring(0, 10);
      result.putIfAbsent(day, () => []).add(Expense.fromMap(row));
    }
    return result;
  }
}

/// Filtre SQL sur `created_at` et exécuteur des lectures ;
/// les dates sont stockées en ISO 8601 local, comparables en texte.
class _Period {
  _Period(DateTime? from, DateTime? to, this.db)
    : sql = [if (from != null) 'created_at >= ?', if (to != null) 'created_at < ?'].join(' AND ').ifEmpty('1 = 1'),
      args = [?from?.toIso8601String(), ?to?.toIso8601String()];

  final String sql;
  final List<Object?> args;

  /// Exécuteur des lectures : base ou transaction.
  final DatabaseExecutor db;
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
