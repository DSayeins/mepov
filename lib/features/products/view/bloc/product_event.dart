part of 'product_bloc.dart';

// ─────────────────────────────────────────────
//  PRODUCT EVENTS
//  Événements optimisés et documentés
// ─────────────────────────────────────────────

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIALISATION & CHARGEMENT
// ─────────────────────────────────────────────

/// Initialisation du bloc
final class ProductInit extends ProductEvent {
  const ProductInit();
}

/// Chargement des produits
final class ProductLoadProducts extends ProductEvent {
  const ProductLoadProducts({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

/// Rafraîchissement des données
final class ProductRefresh extends ProductEvent {
  const ProductRefresh();
}

// ─────────────────────────────────────────────
//  RECHERCHE
// ─────────────────────────────────────────────

/// Recherche de produits
final class ProductSearch extends ProductEvent {
  const ProductSearch(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

// ─────────────────────────────────────────────
//  CRUD
// ─────────────────────────────────────────────

/// Création d'un produit
final class ProductCreate extends ProductEvent {
  const ProductCreate(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

/// Mise à jour d'un produit
final class ProductUpdate extends ProductEvent {
  const ProductUpdate(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

/// Suppression d'un produit
final class ProductDelete extends ProductEvent {
  const ProductDelete(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

// ─────────────────────────────────────────────
//  EXPORT
// ─────────────────────────────────────────────

/// Export des produits
final class ProductExport extends ProductEvent {
  const ProductExport(this.products);

  final List<Product> products;

  @override
  List<Object?> get props => [products];
}

// ─────────────────────────────────────────────
//  FILTRE CATÉGORIE
// ─────────────────────────────────────────────

/// Filtre par catégorie (null = toutes les catégories)
final class ProductFilterByCategory extends ProductEvent {
  const ProductFilterByCategory(this.categoryId);
  final int? categoryId; // null = tout, 0 = sans catégorie, >0 = catégorie spécifique
  @override
  List<Object?> get props => [categoryId];
}
