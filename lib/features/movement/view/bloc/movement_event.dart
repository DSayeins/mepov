part of 'movement_bloc.dart';

// ─────────────────────────────────────────────
//  MOVEMENT EVENTS
//  Événements pour les mouvements de stock
// ─────────────────────────────────────────────

sealed class MovementEvent extends Equatable {
  const MovementEvent();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIALISATION & CHARGEMENT
// ─────────────────────────────────────────────

/// Initialisation du bloc
final class MovementInit extends MovementEvent {
  const MovementInit(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

/// Chargement des données
final class MovementLoad extends MovementEvent {
  const MovementLoad(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

/// Rafraîchissement des données
final class MovementRefresh extends MovementEvent {
  const MovementRefresh(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

// ─────────────────────────────────────────────
//  CRUD
// ─────────────────────────────────────────────

/// Création d'un mouvement
final class MovementCreate extends MovementEvent {
  const MovementCreate(this.movement);

  final Movement movement;

  @override
  List<Object?> get props => [movement];
}

/// Suppression d'un mouvement
final class MovementDelete extends MovementEvent {
  const MovementDelete(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

// ─────────────────────────────────────────────
//  EXPORT
// ─────────────────────────────────────────────

/// Export Excel des mouvements
final class MovementExport extends MovementEvent {
  const MovementExport(this.product, this.movements);

  final Product product;
  final List<Movement> movements;

  @override
  List<Object?> get props => [product, movements];
}
