import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/expense_summary.dart';

// ─────────────────────────────────────────────
//  STATS DATA — Modèle pour les statistiques professionnelles
// ─────────────────────────────────────────────

enum StatsPeriod { day, week, month, year }

/// Agrégat journalier / hebdomadaire / mensuel pour la courbe de tendance.
class DailyStat {
  final String label;
  final int revenue;
  final int count;

  const DailyStat({required this.label, required this.revenue, required this.count});
}

class StatsData {
  const StatsData({
    required this.period,
    required this.totalRevenue,
    required this.totalExpenses,
    required this.salesCount,
    required this.trend,
    required this.bestSellers,
    required this.expenseSummary,
    required this.creditPending,
    required this.activeCreditsCount,
    required this.lastUpdate,
  });

  final StatsPeriod period;
  final int totalRevenue;
  final int totalExpenses;
  final int salesCount;

  /// Données de tendance pour le graphique (barres horizontales).
  final List<DailyStat> trend;

  /// Top articles vendus (par quantité).
  final List<BestSeller> bestSellers;

  /// Répartition des dépenses par catégorie.
  final List<ExpenseSummary> expenseSummary;

  /// Total des crédits restants à percevoir.
  final int creditPending;
  final int activeCreditsCount;
  final DateTime lastUpdate;

  // ── Getters calculés ─────────────────────────
  int get netProfit => totalRevenue - totalExpenses;
  double get profitMargin => totalRevenue > 0 ? (netProfit / totalRevenue) * 100 : 0.0;
  int get averageCart => salesCount > 0 ? totalRevenue ~/ salesCount : 0;
  bool get isProfitable => netProfit >= 0;
}
