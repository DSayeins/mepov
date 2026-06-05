import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/sale.dart';

class TopProduct extends Equatable {
  const TopProduct({required this.productName, required this.quantitySold});

  final String productName;
  final int quantitySold;

  factory TopProduct.fromMap(Map<String, dynamic> map) => TopProduct(
    productName:  map['product_name'] as String,
    quantitySold: map['quantity_sold'] as int,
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

  factory DashboardData.fromMap(Map<String, dynamic> map) => DashboardData(
    salesCount:    map['sales_count']    as int,
    clientsCount:  map['clients_count']  as int,
    ca:            map['ca']             as int,
    totalEncaisse: map['total_encaisse'] as int,
    creditsCount:  map['credits_count']  as int,
    creditsAmount: map['credits_amount'] as int,
    lowStockCount: map['low_stock_count'] as int,
    topProducts: (map['top_products'] as List<dynamic>)
        .map((e) => TopProduct.fromMap(e as Map<String, dynamic>))
        .toList(),
    recentSales: (map['recent_sales'] as List<dynamic>)
        .map((e) => Sale.fromMap(e as Map<String, dynamic>))
        .toList(),
  );

  @override
  List<Object> get props => [
    salesCount, clientsCount, ca, totalEncaisse,
    creditsCount, creditsAmount, lowStockCount,
    topProducts, recentSales,
  ];
}
