part of 'sale_product_bloc.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT EVENTS
// ─────────────────────────────────────────────

sealed class SaleProductEvent extends Equatable {
  const SaleProductEvent();

  @override
  List<Object?> get props => [];
}

/// Initialise et charge les produits
final class SaleProductInit extends SaleProductEvent {
  const SaleProductInit();
}

/// Charge les produits
final class SaleProductLoad extends SaleProductEvent {
  const SaleProductLoad();
}

/// Recherche des produits
final class SaleProductSearch extends SaleProductEvent {
  final String query;

  const SaleProductSearch(this.query);

  @override
  List<Object?> get props => [query];
}

/// Filtre par disponibilité
final class SaleProductFilterAvailable extends SaleProductEvent {
  final bool availableOnly;

  const SaleProductFilterAvailable(this.availableOnly);

  @override
  List<Object?> get props => [availableOnly];
}

/// Rafraîchit les données
final class SaleProductRefresh extends SaleProductEvent {
  const SaleProductRefresh();
}

/// Scan d'un code-barres — recherche le produit correspondant
final class SaleProductScanBarcode extends SaleProductEvent {
  final String barcode;

  const SaleProductScanBarcode(this.barcode);

  @override
  List<Object?> get props => [barcode];
}

/// Filtre par catégorie (null = toutes les catégories)
final class SaleProductFilterByCategory extends SaleProductEvent {
  const SaleProductFilterByCategory(this.categoryId);
  final int? categoryId; // null = toutes, 0 = sans catégorie, >0 = catégorie spécifique
  @override
  List<Object?> get props => [categoryId];
}
