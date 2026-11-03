import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DashboardLocalDatasource {
  const DashboardLocalDatasource(this._db);

  final Database _db;

  /// Indicateurs du tableau de bord. Les flux (ventes, chiffre d'affaires, encaissé) portent sur la
  /// journée de [now] ; les états (clients, crédits en attente, stock faible) sont les valeurs actuelles.
  /// [now] : instant de référence (tests).
  Future<DashboardData> get({DateTime? now}) async {
    final today          = _Day(DatePreset.today.range(now: now));
    // Ventes et crédits ; un remboursement n'est pas une vente.
    final salesCount     = await _count(
      'sales',
      where: "type IN ('sale', 'credit') AND ${today.sql('created_at')}",
      args: today.args,
    );
    final clientsCount   = await _count('clients', where: 'deleted_at IS NULL');
    final ca             = await _sum(
      'SELECT COALESCE(SUM($_signedTotal), 0) AS v FROM sales WHERE ${today.sql('created_at')}',
      today.args,
    );
    final totalEncaisse  = await _totalEncaisse(today);
    final creditsCount   = await _count('sales', where: "type = 'credit' AND status = 'deferred'");
    final creditsAmount  = await _creditsAmount();
    // Même règle que `Product.isLowStock` (liste et statistiques des articles) : rupture comprise.
    final lowStockCount  = await _count('products', where: 'quantity <= alert_threshold AND deleted_at IS NULL');
    final topProducts    = await _topProducts(now: now);
    final recentSales    = await _recentSales();
    final stats          = await _monthlyStats(now: now);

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

  /// Montant d'une vente dans le chiffre d'affaires : ventes et crédits en positif, remboursements en
  /// négatif (leur total est enregistré positif).
  static const _signedTotal = "CASE WHEN type = 'refund' THEN -total ELSE total END";

  Future<int> _count(String table, {String? where, List<Object?> args = const []}) async {
    final sql = where != null
        ? 'SELECT COUNT(*) AS v FROM $table WHERE $where'
        : 'SELECT COUNT(*) AS v FROM $table';
    final rows = await _db.rawQuery(sql, args);
    return (rows.first['v'] as num).toInt();
  }

  Future<int> _sum(String sql, [List<Object?> args = const []]) async {
    final rows = await _db.rawQuery(sql, args);
    return (rows.first['v'] as num).toInt();
  }

  /// Paiements reçus sur la journée (ventes comptant, acomptes et règlements de crédits : chaque vente
  /// comptant a déjà son paiement), moins les remboursements de la journée (dépenses liées à une vente).
  /// Mêmes définitions que la caisse (`CashierEntry.payment` et `refund`).
  Future<int> _totalEncaisse(_Day day) async {
    final rows = await _db.rawQuery('''
      SELECT
        COALESCE((SELECT SUM(amount) FROM payments WHERE ${day.sql('created_at')}), 0) -
        COALESCE((SELECT SUM(amount) FROM expenses WHERE sale_id IS NOT NULL AND ${day.sql('created_at')}), 0) AS v
    ''', [...day.args, ...day.args]);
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

  /// Cinq articles les plus vendus du mois en cours, par quantité nette (ventes et crédits, moins les
  /// remboursements), regroupés par article sous leur nom actuel ; articles supprimés exclus. Même
  /// calcul que `ProductLocalDatasource.getSalesByProduct` (requête recopiée : pas de dépendance entre
  /// features) : toute correction de l'une vaut pour l'autre.
  Future<List<TopProduct>> _topProducts({DateTime? now}) async {
    final (from, to) = DatePreset.thisMonth.range(now: now);
    final rows = await _db.rawQuery('''
      SELECT p.name AS product_name,
             SUM(CASE WHEN s.type = 'refund' THEN -si.quantity ELSE si.quantity END) AS quantity_sold
      FROM sale_items si
      JOIN sales s ON s.id = si.sale_id AND s.created_at >= ? AND s.created_at < ?
      JOIN products p ON p.id = si.product_id
      WHERE p.deleted_at IS NULL
      GROUP BY p.id
      HAVING quantity_sold > 0
      ORDER BY quantity_sold DESC, p.name
      LIMIT 5
    ''', [from.toIso8601String(), to.toIso8601String()]);
    return rows.map(TopProduct.fromMap).toList();
  }

  /// Cinq dernières ventes, complètes : client (nom affiché sous la date), lignes et paiements (fenêtre
  /// de détail ouverte depuis le tableau de bord).
  Future<List<Sale>> _recentSales() async {
    final rows = await _db.query('sales', orderBy: 'created_at DESC', limit: 5);
    final sales = rows.map(Sale.fromMap).toList();
    if (sales.isEmpty) return sales;

    // Au plus cinq ventes : la liste d'identifiants reste loin du plafond de variables de SQLite.
    Future<List<Map<String, Object?>>> inList(String table, String column, Iterable<String> ids) =>
        _db.query(table, where: '$column IN (${List.filled(ids.length, '?').join(', ')})', whereArgs: ids.toList());

    final saleIds = [for (final s in sales) s.id];
    final itemsBySale = <String, List<SaleItem>>{};
    for (final item in (await inList('sale_items', 'sale_id', saleIds)).map(SaleItem.fromMap)) {
      itemsBySale.putIfAbsent(item.saleId, () => []).add(item);
    }
    final paymentsBySale = <String, List<Payment>>{};
    for (final payment in (await inList('payments', 'sale_id', saleIds)).map(Payment.fromMap)) {
      paymentsBySale.putIfAbsent(payment.saleId, () => []).add(payment);
    }
    final clientIds = {for (final s in sales) ?s.clientId};
    final clients = {
      if (clientIds.isNotEmpty)
        for (final c in (await inList('clients', 'id', clientIds)).map(Client.fromMap)) c.id: c,
    };

    return [
      for (final s in sales)
        s.copyWith(
          client: clients[s.clientId],
          items: itemsBySale[s.id] ?? const [],
          payments: paymentsBySale[s.id] ?? const [],
        ),
    ];
  }

  /// CA par mois pour l'année en cours — clé : numéro du mois (1–12).
  Future<Map<int, int>> _monthlyStats({DateTime? now}) async {
    final year = (now ?? DateTime.now()).year.toString();
    final rows = await _db.rawQuery('''
      SELECT CAST(strftime('%m', created_at) AS INTEGER) AS month,
             COALESCE(SUM($_signedTotal), 0) AS ca
      FROM sales
      WHERE strftime('%Y', created_at) = ?
      GROUP BY month
    ''', [year]);

    return {for (final r in rows) (r['month'] as num).toInt(): (r['ca'] as num).toInt()};
  }
}

/// Journée de référence : début inclus, fin exclue ; dates comparées au format enregistré.
class _Day {
  _Day((DateTime, DateTime) range) : args = [range.$1.toIso8601String(), range.$2.toIso8601String()];

  final List<Object?> args;

  String sql(String column) => '$column >= ? AND $column < ?';
}
