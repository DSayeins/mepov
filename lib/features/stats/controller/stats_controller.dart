import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/expense_summary.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/stats_data.dart';
import 'package:mepov/cores/request/dashboard_request.dart';
import 'package:mepov/cores/request/expense_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

// ─────────────────────────────────────────────
//  STATS CONTROLLER
// ─────────────────────────────────────────────

class StatsController {
  final _dashboardRequest = DashboardRequest();
  final _expenseRequest = ExpenseRequest();
  final _saleRequest = SaleRequest();

  Future<StatsData> getStats(StatsPeriod period) async {
    final from = _periodStart(period);

    final results = await Future.wait([
      _dashboardRequest.getSalesSince(from),
      _expenseRequest.getExpensesSince(from),
      _saleRequest.getBestSellers(),
      _saleRequest.getCredits(),
    ]);

    final sales = results[0] as List<Sale>;
    final expenses = results[1] as List<Expense>;
    final bestSellers = results[2] as List<BestSeller>;
    final credits = results[3] as List<Sale>;

    final totalRevenue = sales.fold<int>(0, (sum, s) => sum + s.net);
    final totalExpenses = expenses.fold<int>(0, (sum, e) => sum + e.amount);

    // Regroupe les dépenses par description (agrégat côté Dart pour la période filtrée)
    final expenseMap = <String, int>{};
    for (final e in expenses) {
      expenseMap[e.description] = (expenseMap[e.description] ?? 0) + e.amount;
    }
    final expenseSummary = expenseMap.entries
        .map((e) => ExpenseSummary(description: e.key, amount: e.value))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return StatsData(
      period: period,
      totalRevenue: totalRevenue,
      totalExpenses: totalExpenses,
      salesCount: sales.length,
      trend: _buildTrend(sales, period),
      bestSellers: bestSellers,
      expenseSummary: expenseSummary,
      creditPending: credits.fold<int>(0, (sum, s) => sum + s.remain),
      activeCreditsCount: credits.where((s) => s.remain > 0).length,
      lastUpdate: DateTime.now(),
    );
  }

  // ── Calcul de la date de début selon la période ──────────────────────────

  DateTime _periodStart(StatsPeriod period) {
    final now = DateTime.now();
    return switch (period) {
      StatsPeriod.day => DateTime(now.year, now.month, now.day),
      StatsPeriod.week => DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6)),
      StatsPeriod.month => DateTime(now.year, now.month, 1),
      StatsPeriod.year => DateTime(now.year, 1, 1),
    };
  }

  // ── Construction de la tendance ──────────────────────────────────────────

  List<DailyStat> _buildTrend(List<Sale> sales, StatsPeriod period) {
    final now = DateTime.now();

    switch (period) {
      // Jour → 6 tranches de 4 heures (00h-04h, 04h-08h, …)
      case StatsPeriod.day:
        return List.generate(6, (i) {
          final h = i * 4;
          final filtered = sales.where((s) => s.date.hour >= h && s.date.hour < h + 4);
          return DailyStat(
            label: '${h.toString().padLeft(2, '0')}h',
            revenue: filtered.fold(0, (sum, s) => sum + s.net),
            count: filtered.length,
          );
        });

      // Semaine → 7 jours glissants
      case StatsPeriod.week:
        return List.generate(7, (i) {
          final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i));
          const labels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
          final filtered = sales.where((s) {
            final sd = DateTime(s.date.year, s.date.month, s.date.day);
            return sd == day;
          });
          return DailyStat(
            label: labels[day.weekday - 1],
            revenue: filtered.fold(0, (sum, s) => sum + s.net),
            count: filtered.length,
          );
        });

      // Mois → semaines (S1, S2, …)
      case StatsPeriod.month:
        final firstDay = DateTime(now.year, now.month, 1);
        final weeks = <DailyStat>[];
        for (var w = 0; w < 5; w++) {
          final weekStart = firstDay.add(Duration(days: w * 7));
          if (weekStart.month != now.month) break;
          final weekEnd = weekStart.add(const Duration(days: 6));
          final filtered = sales.where(
            (s) => !s.date.isBefore(weekStart) && s.date.isBefore(weekEnd.add(const Duration(days: 1))),
          );
          weeks.add(DailyStat(
            label: 'S${w + 1}',
            revenue: filtered.fold(0, (sum, s) => sum + s.net),
            count: filtered.length,
          ));
        }
        return weeks;

      // Année → 12 mois
      case StatsPeriod.year:
        const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
        return List.generate(12, (m) {
          final filtered = sales.where((s) => s.date.month == m + 1 && s.date.year == now.year);
          return DailyStat(
            label: months[m],
            revenue: filtered.fold(0, (sum, s) => sum + s.net),
            count: filtered.length,
          );
        });
    }
  }
}
