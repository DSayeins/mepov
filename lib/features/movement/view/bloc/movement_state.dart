part of 'movement_bloc.dart';

// ─────────────────────────────────────────────
//  MOVEMENT STATES
//  États pour les mouvements de stock
// ─────────────────────────────────────────────

sealed class MovementState extends Equatable {
  const MovementState();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIAL
// ─────────────────────────────────────────────

/// État initial
final class MovementInitial extends MovementState {
  const MovementInitial();
}

// ─────────────────────────────────────────────
//  CHARGEMENT
// ─────────────────────────────────────────────

/// Chargement en cours
final class MovementLoading extends MovementState {
  const MovementLoading();
}

/// Données chargées
final class MovementLoaded extends MovementState {
  const MovementLoaded({required this.movements, required this.product});

  final List<Movement> movements;
  final Product product;

  @override
  List<Object?> get props => [movements, product];
}

// ─────────────────────────────────────────────
//  TRAITEMENT
// ─────────────────────────────────────────────

/// Traitement en cours
final class MovementProcessing extends MovementState {
  const MovementProcessing();
}

// ─────────────────────────────────────────────
//  SUCCÈS
// ─────────────────────────────────────────────

/// Mouvement créé
final class MovementCreated extends MovementState {
  const MovementCreated();
}

/// Mouvement supprimé
final class MovementDeleted extends MovementState {
  const MovementDeleted();
}

/// Export réussi
final class MovementExported extends MovementState {
  const MovementExported();
}

// ─────────────────────────────────────────────
//  EXPORT
// ─────────────────────────────────────────────

/// Export en cours
final class MovementExporting extends MovementState {
  const MovementExporting();
}

// ─────────────────────────────────────────────
//  ERREUR
// ─────────────────────────────────────────────

/// Erreur
final class MovementError extends MovementState {
  const MovementError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
