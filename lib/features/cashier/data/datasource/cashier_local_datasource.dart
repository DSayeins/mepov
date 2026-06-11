import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class CashierLocalDatasource {
  const CashierLocalDatasource(this._db);

  final Database _db;

  Future<List<CashierEntry>> getAll() async {
    final salesByDay = await _sumByDay(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(total)  AS total FROM sales    WHERE type = 'sale' GROUP BY day",
    );
    final paymentsByDay = await _sumByDay(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(amount) AS total FROM payments GROUP BY day",
    );
    final expensesByDay = await _sumByDay(
      "SELECT strftime('%Y-%m-%d', created_at) AS day, SUM(amount) AS total FROM expenses GROUP BY day",
    );

    final days = <String>{...salesByDay.keys, ...paymentsByDay.keys, ...expensesByDay.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    return days
        .map(
          (day) => CashierEntry(
            id: day,
            createdAt: DateTime.parse(day),
            payment: (salesByDay[day] ?? 0) + (paymentsByDay[day] ?? 0),
            expense: expensesByDay[day] ?? 0,
          ),
        )
        .toList();
  }

  Future<Map<String, int>> _sumByDay(String sql) async {
    final rows = await _db.rawQuery(sql);
    return {for (final r in rows) r['day'] as String: (r['total'] as num).toInt()};
  }
}
