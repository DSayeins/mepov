import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';

/// Indicateurs de l'onglet « Statistiques » des articles, chargés en une fois.
class ProductStats extends Equatable {
  const ProductStats({this.bestSellers = const [], this.worstSellers = const [], this.lowMovement = const []});

  final List<ProductSalesStat> bestSellers;
  final List<ProductSalesStat> worstSellers;

  /// Articles en stock avec peu de mouvements récents.
  final List<Product> lowMovement;

  @override
  List<Object?> get props => [bestSellers, worstSellers, lowMovement];
}
