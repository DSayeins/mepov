import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class CashierLocalDatasource {
  const CashierLocalDatasource(this._db);

  final Database _db;

  Future<List<CashierEntry>> getAll() async {
    final paymentsByDay = await _sumByDay(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(amount) AS total FROM payments GROUP BY day",
    );
    final expensesByDay = await _sumByDay(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(amount) AS total FROM expenses WHERE sale_id IS NULL GROUP BY day",
    );
    final refundsByDay = await _sumByDay(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(amount) AS total FROM expenses WHERE sale_id IS NOT NULL GROUP BY day",
    );

    final salesByDay = await _salesByDay("type IN ('sale', 'credit')");
    final refundSalesByDay = await _salesByDay("type = 'refund'");
    final expenseItemsByDay = await _expenseItemsByDay();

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
            payment: paymentsByDay[day] ?? 0,
            expense: expensesByDay[day] ?? 0,
            refund: refundsByDay[day] ?? 0,
            saleItems: salesByDay[day] ?? [],
            expenseItems: expenseItemsByDay[day] ?? [],
            refundItems: refundSalesByDay[day] ?? [],
          ),
        )
        .toList();
  }

  Future<Map<String, int>> _sumByDay(String sql) async {
    final rows = await _db.rawQuery(sql);
    return {for (final r in rows) r['day'] as String: (r['total'] as num).toInt()};
  }

  Future<Map<String, List<Sale>>> _salesByDay(String whereClause) async {
    final rows = await _db.rawQuery("SELECT * FROM sales WHERE $whereClause ORDER BY created_at DESC");
    if (rows.isEmpty) return {};

    final sales = rows.map(Sale.fromMap).toList();
    final saleIds = sales.map((s) => "'${s.id}'").join(',');

    final itemRows = await _db.rawQuery("SELECT * FROM sale_items WHERE sale_id IN ($saleIds)");
    final itemsBySaleId = <String, List<SaleItem>>{};
    for (final row in itemRows) {
      itemsBySaleId.putIfAbsent(row['sale_id'] as String, () => []).add(SaleItem.fromMap(row));
    }

    final result = <String, List<Sale>>{};
    for (int i = 0; i < sales.length; i++) {
      final sale = sales[i];
      final day = (rows[i]['created_at'] as String).substring(0, 10);
      result.putIfAbsent(day, () => []).add(sale.copyWith(items: itemsBySaleId[sale.id] ?? []));
    }
    return result;
  }

  Future<Map<String, List<Expense>>> _expenseItemsByDay() async {
    final rows = await _db.rawQuery("SELECT * FROM expenses WHERE sale_id IS NULL ORDER BY created_at DESC");
    final result = <String, List<Expense>>{};
    for (final row in rows) {
      final day = (row['created_at'] as String).substring(0, 10);
      result.putIfAbsent(day, () => []).add(Expense.fromMap(row));
    }
    return result;
  }
}
