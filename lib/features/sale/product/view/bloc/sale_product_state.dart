part of 'sale_product_bloc.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT STATES
// ─────────────────────────────────────────────

sealed class SaleProductState extends Equatable {
  const SaleProductState();

  @override
  List<Object> get props => [];
}

/// État initial
final class SaleProductInitial extends SaleProductState {
  const SaleProductInitial();
}

/// Chargement en cours
final class SaleProductLoading extends SaleProductState {
  const SaleProductLoading();
}

/// Produits chargés avec succès
final class SaleProductLoaded extends SaleProductState {
  final List<Product> products;

  const SaleProductLoaded({required this.products});

  @override
  List<Object> get props => [products];
}

/// Erreur survenue
final class SaleProductError extends SaleProductState {
  final String message;

  const SaleProductError(this.message);

  @override
  List<Object> get props => [message];
}

/// Produit trouvé par code-barres → prêt à être ajouté au panier
final class SaleProductBarcodeFound extends SaleProductState {
  final Product product;

  const SaleProductBarcodeFound(this.product);

  @override
  List<Object> get props => [product];
}

/// Aucun produit trouvé pour ce code-barres
final class SaleProductBarcodeNotFound extends SaleProductState {
  final String barcode;

  const SaleProductBarcodeNotFound(this.barcode);

  @override
  List<Object> get props => [barcode];
}
