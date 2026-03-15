// ─────────────────────────────────────────────
//  DASHBOARD STATS
// ─────────────────────────────────────────────

import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';

class DashboardStats {
  const DashboardStats({
    required this.dailyRevenue,
    required this.weeklyRevenue,
    required this.monthlyRevenue,
    required this.totalSales,
    required this.outOfStockProducts,
    required this.nearThresholdProducts,
    required this.recentSales,
    required this.cashierNumber,
    required this.averageCartValue,
    required this.growthRate,
    required this.totalCreditRemaining,
    required this.activeCreditsCount,
    required this.overdueCredits,
    required this.lastUpdate,
  });

  final int dailyRevenue;
  final int weeklyRevenue;
  final int monthlyRevenue;
  final int totalSales;
  final List<Product> outOfStockProducts;

  /// Produits proches du seuil d'alerte (quantity <= alert+2) mais pas encore en rupture.
  final List<Product> nearThresholdProducts;
  final List<Sale> recentSales;
  final String cashierNumber;
  final double averageCartValue;
  final double growthRate;
  final int totalCreditRemaining;
  final int activeCreditsCount;
  final List<CreditData> overdueCredits;
  final DateTime lastUpdate;

  int get overdueCreditsCount => overdueCredits.length;

  // Getters dérivés — évite de stocker les counts en doublon
  int get outOfStockCount => outOfStockProducts.length;
  int get nearThresholdCount => nearThresholdProducts.length;

  @override
  String toString() =>
      'DashboardStats('
      'daily: $dailyRevenue, '
      'weekly: $weeklyRevenue, '
      'monthly: $monthlyRevenue, '
      'sales: $totalSales, '
      'avgCart: $averageCartValue, '
      'growth: ${growthRate.toStringAsFixed(1)}%, '
      'outOfStock: $outOfStockCount, '
      'nearThreshold: $nearThresholdCount, '
      'credits: $totalCreditRemaining'
      ')';
}
