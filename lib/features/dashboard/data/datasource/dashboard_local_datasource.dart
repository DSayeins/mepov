import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DashboardLocalDatasource {
  const DashboardLocalDatasource(this._db);

  final Database _db;

  Future<DashboardData> get() async {
    final salesCount     = await _count('sales');
    final clientsCount   = await _count('clients', where: 'deleted_at IS NULL');
    final ca             = await _sum('SELECT COALESCE(SUM(total), 0) AS v FROM sales');
    final totalEncaisse  = await _totalEncaisse();
    final creditsCount   = await _count('sales', where: "type = 'credit' AND status = 'deferred'");
    final creditsAmount  = await _creditsAmount();
    final lowStockCount  = await _count(
      'products',
      where: 'alert_threshold > 0 AND quantity <= alert_threshold AND deleted_at IS NULL',
    );
    final topProducts    = await _topProducts();
    final recentSales    = await _recentSales();
    final stats          = await _monthlyStats();

    return DashboardData(
      salesCount:    salesCount,
      clientsCount:  clientsCount,
      ca:            ca,
      totalEncaisse: totalEncaisse,
      creditsCount:  creditsCount,
      creditsAmount: creditsAmount,
      lowStockCount: lowStockCount,
      topProducts:   topProducts,
      recentSales:   recentSales,
      stats:         stats,
    );
  }

  // ─────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────

  Future<int> _count(String table, {String? where}) async {
    final sql = where != null
        ? 'SELECT COUNT(*) AS v FROM $table WHERE $where'
        : 'SELECT COUNT(*) AS v FROM $table';
    final rows = await _db.rawQuery(sql);
    return (rows.first['v'] as num).toInt();
  }

  Future<int> _sum(String sql) async {
    final rows = await _db.rawQuery(sql);
    return (rows.first['v'] as num).toInt();
  }

  /// Ventes directes (type='sale') + paiements reçus sur crédits.
  Future<int> _totalEncaisse() async {
    final rows = await _db.rawQuery('''
      SELECT
        COALESCE((SELECT SUM(total)  FROM sales    WHERE type = 'sale'), 0) +
        COALESCE((SELECT SUM(amount) FROM payments), 0) AS v
    ''');
    return (rows.first['v'] as num).toInt();
  }

  /// Restant dû = total des crédits différés - paiements reçus sur ces crédits.
  Future<int> _creditsAmount() async {
    final rows = await _db.rawQuery('''
      SELECT COALESCE(SUM(s.total), 0) - COALESCE(SUM(p.paid), 0) AS v
      FROM sales s
      LEFT JOIN (
        SELECT sale_id, SUM(amount) AS paid FROM payments GROUP BY sale_id
      ) p ON s.id = p.sale_id
      WHERE s.type = 'credit' AND s.status = 'deferred'
    ''');
    return (rows.first['v'] as num).toInt();
  }

  Future<List<TopProduct>> _topProducts() async {
    final rows = await _db.rawQuery('''
      SELECT product_name, SUM(quantity) AS quantity_sold
      FROM sale_items
      GROUP BY product_name
      ORDER BY quantity_sold DESC
      LIMIT 5
    ''');
    return rows.map(TopProduct.fromMap).toList();
  }

  Future<List<Sale>> _recentSales() async {
    final rows = await _db.query('sales', orderBy: 'created_at DESC', limit: 5);
    return rows.map(Sale.fromMap).toList();
  }

  /// CA par mois pour l'année en cours — clé : numéro du mois (1–12).
  Future<Map<int, int>> _monthlyStats() async {
    final year = DateTime.now().year.toString();
    final rows = await _db.rawQuery('''
      SELECT CAST(strftime('%m', created_at) AS INTEGER) AS month,
             COALESCE(SUM(total), 0) AS ca
      FROM sales
      WHERE strftime('%Y', created_at) = ?
      GROUP BY month
    ''', [year]);

    return {for (final r in rows) (r['month'] as num).toInt(): (r['ca'] as num).toInt()};
  }
}
