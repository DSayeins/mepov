import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';

/// Indicateurs de l'onglet « Statistiques » des articles, chargés en une fois.
class ProductStats extends Equatable {
  const ProductStats({this.bestSellers = const [], this.worstSellers = const [], this.lowMovement = const []});

  /// Fenêtre d'observation des articles peu mouvementés, en jours ; un article plus récent n'y figure pas.
  static const int lowMovementDays = 30;

  /// Un article est peu mouvementé s'il a eu moins de mouvements que ce seuil sur la fenêtre.
  static const int lowMovementMaxMovements = 3;

  final List<ProductSalesStat> bestSellers;
  final List<ProductSalesStat> worstSellers;

  /// Articles en stock, créés depuis au moins [lowMovementDays] jours, avec moins de
  /// [lowMovementMaxMovements] mouvements sur cette période.
  final List<Product> lowMovement;

  @override
  List<Object?> get props => [bestSellers, worstSellers, lowMovement];
}
