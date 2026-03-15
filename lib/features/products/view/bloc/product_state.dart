part of 'product_bloc.dart';

// ─────────────────────────────────────────────
//  PRODUCT STATES
//  États optimisés et documentés
// ─────────────────────────────────────────────

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIAL
// ─────────────────────────────────────────────

/// État initial
final class ProductInitial extends ProductState {
  const ProductInitial();
}

// ─────────────────────────────────────────────
//  CHARGEMENT
// ─────────────────────────────────────────────

/// Chargement en cours
final class ProductLoading extends ProductState {
  const ProductLoading();
}

/// Produits chargés
final class ProductLoaded extends ProductState {
  const ProductLoaded({required this.products});

  final List<Product> products;

  @override
  List<Object?> get props => [products];
}

// ─────────────────────────────────────────────
//  TRAITEMENT
// ─────────────────────────────────────────────

/// Traitement en cours (création/mise à jour/suppression)
final class ProductProcessing extends ProductState {
  const ProductProcessing();
}

// ─────────────────────────────────────────────
//  SUCCÈS
// ─────────────────────────────────────────────

/// Produit créé
final class ProductCreated extends ProductState {
  const ProductCreated();
}

/// Produit mis à jour
final class ProductUpdated extends ProductState {
  const ProductUpdated();
}

/// Produit supprimé
final class ProductDeleted extends ProductState {
  const ProductDeleted();
}

/// Export réussi
final class ProductExported extends ProductState {
  const ProductExported();
}

// ─────────────────────────────────────────────
//  EXPORT
// ─────────────────────────────────────────────

/// Export en cours
final class ProductExporting extends ProductState {
  const ProductExporting();
}

// ─────────────────────────────────────────────
//  ERREUR
// ─────────────────────────────────────────────

/// Erreur
final class ProductError extends ProductState {
  const ProductError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
