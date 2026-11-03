import 'package:equatable/equatable.dart';

/// Critère des classements « Plus vendus » et « Moins vendus ».
enum ProductSalesSort { quantity, revenue }

/// Ventes d'un article : ligne des classements « Plus vendus » et « Moins vendus ».
class ProductSalesStat extends Equatable {
  const ProductSalesStat({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    this.revenue = 0,
  });

  factory ProductSalesStat.fromMap(Map<String, dynamic> map) => ProductSalesStat(
    productId: map['product_id'] as String,
    productName: map['product_name'] as String? ?? '',
    quantitySold: (map['quantity_sold'] as num?)?.toInt() ?? 0,
    revenue: (map['revenue'] as num?)?.toInt() ?? 0,
  );

  final String productId;

  /// Nom actuel de l'article (pas celui figé sur les lignes de vente).
  final String productName;
  final int quantitySold;

  /// Chiffre d'affaires net : sous-total des lignes moins la part de la remise globale de chaque vente,
  /// au prorata ; remboursements déduits.
  final int revenue;

  @override
  List<Object?> get props => [productId, productName, quantitySold, revenue];
}
