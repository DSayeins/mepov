import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/dashboard_stats.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/credit_request.dart';
import 'package:mepov/cores/request/dashboard_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

// ─────────────────────────────────────────────
//  DASHBOARD CONTROLLER
// ─────────────────────────────────────────────

class DashboardController {
  final _cashierRequest = CashierRequest();
  final _productRequest = ProductRequest();
  final _dashboardRequest = DashboardRequest();
  final _saleRequest = SaleRequest();
  final _creditRequest = CreditRequest();

  Future<DashboardStats> getStats() async {
    final results = await Future.wait([
      _dashboardRequest.getMonthlySales(),     // toutes les ventes du mois (calculs KPIs)
      _productRequest.getLowStock(margin: 0),  // ruptures strictes (quantity <= alert)
      _productRequest.getLowStock(margin: 2),  // proches du seuil (quantity <= alert+2)
      _cashierRequest.getFirst(order: 'id DESC'),
      _saleRequest.getCredits(),
      _creditRequest.getOverdueCredits(),      // crédits en retard (> 30 jours)
    ]);

    final monthlySales = results[0] as List<Sale>;
    final outOfStock = results[1] as List<Product>;
    final lowStockRaw = results[2] as List<Product>;
    final cashier = results[3] as Cashier?;
    final credits = results[4] as List<Sale>;
    final overdueCredits = results[5] as List<CreditData>;

    // Produits proches du seuil mais pas encore en rupture
    final nearThreshold = lowStockRaw.where((p) => !outOfStock.any((o) => o.id == p.id)).toList();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    var dailyRevenue = 0;
    var dailySalesCount = 0;
    var yesterdayRevenue = 0;
    var weeklyRevenue = 0;

    for (final sale in monthlySales) {
      final saleDay = DateTime(sale.date.year, sale.date.month, sale.date.day);
      if (saleDay == today) {
        dailyRevenue += sale.net;
        dailySalesCount++;
      }
      if (saleDay == yesterday) yesterdayRevenue += sale.net;
      if (sale.date.isAfter(weekAgo)) weeklyRevenue += sale.net;
    }

    // monthlyRevenue = somme de toutes les ventes (déjà filtrées sur le mois courant)
    final monthlyRevenue = monthlySales.fold<int>(0, (sum, s) => sum + s.net);

    final avgCartValue = dailySalesCount > 0 ? dailyRevenue / dailySalesCount : 0.0;
    final growthRate = yesterdayRevenue == 0
        ? (dailyRevenue > 0 ? 100.0 : 0.0)
        : ((dailyRevenue - yesterdayRevenue) / yesterdayRevenue) * 100;
    final totalCreditRemaining = credits.fold<int>(0, (sum, s) => sum + s.remain);
    final activeCreditsCount = credits.where((s) => s.remain > 0).length;

    return DashboardStats(
      dailyRevenue: dailyRevenue,
      weeklyRevenue: weeklyRevenue,
      monthlyRevenue: monthlyRevenue,
      totalSales: dailySalesCount,
      outOfStockProducts: List.unmodifiable(outOfStock),
      nearThresholdProducts: List.unmodifiable(nearThreshold),
      recentSales: List.unmodifiable(monthlySales.take(10).toList()),
      cashierNumber: cashier?.number ?? 'N/A',
      averageCartValue: avgCartValue,
      growthRate: growthRate,
      totalCreditRemaining: totalCreditRemaining,
      activeCreditsCount: activeCreditsCount,
      overdueCredits: List.unmodifiable(overdueCredits),
      lastUpdate: now,
    );
  }
}
