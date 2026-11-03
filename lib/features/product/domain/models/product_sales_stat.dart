import 'package:equatable/equatable.dart';

/// Ventes d'un article : ligne des classements « Plus vendus » et « Moins vendus ».
class ProductSalesStat extends Equatable {
  const ProductSalesStat({required this.productName, required this.quantitySold});

  factory ProductSalesStat.fromMap(Map<String, dynamic> map) => ProductSalesStat(
    productName: map['product_name'] as String? ?? '',
    quantitySold: (map['quantity_sold'] as num?)?.toInt() ?? 0,
  );

  final String productName;
  final int quantitySold;

  @override
  List<Object?> get props => [productName, quantitySold];
}
