part of 'customer_bloc.dart';

// ─────────────────────────────────────────────
//  CUSTOMER STATES
//  États pour la gestion des clients
// ─────────────────────────────────────────────

sealed class CustomerState extends Equatable {
  const CustomerState();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIAL
// ─────────────────────────────────────────────

/// État initial
final class CustomerInitial extends CustomerState {
  const CustomerInitial();
}

// ─────────────────────────────────────────────
//  CHARGEMENT
// ─────────────────────────────────────────────

/// Chargement en cours
final class CustomerLoading extends CustomerState {
  const CustomerLoading();
}

/// Clients chargés
final class CustomerLoaded extends CustomerState {
  const CustomerLoaded({required this.customers});

  final List<Customer> customers;

  @override
  List<Object?> get props => [customers];
}

// ─────────────────────────────────────────────
//  TRAITEMENT
// ─────────────────────────────────────────────

/// Traitement en cours (création/mise à jour/suppression)
final class CustomerProcessing extends CustomerState {
  const CustomerProcessing();
}

// ─────────────────────────────────────────────
//  SUCCÈS
// ─────────────────────────────────────────────

/// Client créé
final class CustomerCreated extends CustomerState {
  const CustomerCreated();
}

/// Client mis à jour
final class CustomerUpdated extends CustomerState {
  const CustomerUpdated();
}

/// Client supprimé
final class CustomerDeleted extends CustomerState {
  const CustomerDeleted();
}

// ─────────────────────────────────────────────
//  ERREUR
// ─────────────────────────────────────────────

/// Erreur
final class CustomerError extends CustomerState {
  const CustomerError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
