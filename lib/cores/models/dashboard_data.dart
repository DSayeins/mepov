import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/sale.dart';

class TopProduct extends Equatable {
  const TopProduct({required this.productName, required this.quantitySold});

  final String productName;
  final int quantitySold;

  Map<String, dynamic> toMap() => {'product_name': productName, 'quantity_sold': quantitySold};

  factory TopProduct.fromMap(Map<String, dynamic> map) => TopProduct(
    productName: map['product_name'] as String,
    quantitySold: switch (map['quantity_sold']) {
      int v => v,
      String v => int.parse(v),
      _ => 0,
    },
  );

  @override
  List<Object> get props => [productName, quantitySold];
}

class DashboardData extends Equatable {
  const DashboardData({
    required this.salesCount,
    required this.clientsCount,
    required this.ca,
    required this.totalEncaisse,
    required this.creditsCount,
    required this.creditsAmount,
    required this.lowStockCount,
    required this.topProducts,
    required this.recentSales,
    required this.stats,
  });

  final int salesCount;
  final int clientsCount;
  final int ca;
  final int totalEncaisse;
  final int creditsCount;
  final int creditsAmount;
  final int lowStockCount;
  final List<TopProduct> topProducts;
  final List<Sale> recentSales;

  /// CA mensuel — clé : numéro du mois (1–12), valeur : montant.
  final Map<int, int> stats;

  static int _toInt(dynamic v) => switch (v) {
    int i => i,
    String s => int.parse(s),
    _ => 0,
  };

  Map<String, dynamic> toMap() => {
    'sales_count': salesCount,
    'clients_count': clientsCount,
    'ca': ca,
    'total_encaisse': totalEncaisse,
    'credits_count': creditsCount,
    'credits_amount': creditsAmount,
    'low_stock_count': lowStockCount,
    'top_products': topProducts.map((p) => p.toMap()).toList(),
    'recent_sales': recentSales
        .map(
          (s) => {
            'id': s.id,
            'type': s.type.toDb(),
            'status': s.status.toDb(),
            'total': s.total,
            'created_at': s.createdAt.toIso8601String(),
            if (s.clientId != null) 'client_id': s.clientId,
          },
        )
        .toList(),
    'stats': stats.map((k, v) => MapEntry(k.toString(), v)),
  };

  factory DashboardData.fromMap(Map<String, dynamic> map) => DashboardData(
    salesCount: _toInt(map['sales_count']),
    clientsCount: _toInt(map['clients_count']),
    ca: _toInt(map['ca']),
    totalEncaisse: _toInt(map['total_encaisse']),
    creditsCount: _toInt(map['credits_count']),
    creditsAmount: _toInt(map['credits_amount']),
    lowStockCount: _toInt(map['low_stock_count']),
    topProducts: (map['top_products'] as List<dynamic>)
        .map((e) => TopProduct.fromMap(e as Map<String, dynamic>))
        .toList(),
    recentSales: (map['recent_sales'] as List<dynamic>).map((e) => Sale.fromMap(e as Map<String, dynamic>)).toList(),
    stats: (map['stats'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(int.parse(k), _toInt(v))),
  );

  @override
  List<Object> get props => [
    salesCount,
    clientsCount,
    ca,
    totalEncaisse,
    creditsCount,
    creditsAmount,
    lowStockCount,
    topProducts,
    recentSales,
    stats,
  ];
}
