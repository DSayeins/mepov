import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/product.dart';

/// Valeur du stock en rayon, au prix d'achat et au prix de vente. Un stock nul ou négatif (transfert
/// envoyé au-delà du stock) ne compte pas : il ne fait pas baisser le total.
class StockValue extends Equatable {
  const StockValue({required this.purchase, required this.sale, required this.missingPurchasePrice});

  factory StockValue.of(List<Product> products) {
    final inStock = products.where((p) => p.quantity > 0);
    return StockValue(
      purchase: inStock.fold(0, (sum, p) => sum + (p.purchasePrice ?? 0) * p.quantity),
      sale: inStock.fold(0, (sum, p) => sum + p.price * p.quantity),
      missingPurchasePrice: inStock.where((p) => p.purchasePrice == null).length,
    );
  }

  /// Articles en stock dont le prix d'achat est connu.
  final int purchase;
  final int sale;

  /// Articles en stock sans prix d'achat, absents de [purchase].
  final int missingPurchasePrice;

  @override
  List<Object?> get props => [purchase, sale, missingPurchasePrice];
}
