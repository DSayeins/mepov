part of 'customer_bloc.dart';

// ─────────────────────────────────────────────
//  CUSTOMER EVENTS
//  Événements pour la gestion des clients
// ─────────────────────────────────────────────

sealed class CustomerEvent extends Equatable {
  const CustomerEvent();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIALISATION & CHARGEMENT
// ─────────────────────────────────────────────

/// Initialisation du bloc
final class CustomerInit extends CustomerEvent {
  const CustomerInit();
}

/// Chargement des clients
final class CustomerLoadCustomers extends CustomerEvent {
  const CustomerLoadCustomers();
}

/// Rafraîchissement des données
final class CustomerRefresh extends CustomerEvent {
  const CustomerRefresh();
}

// ─────────────────────────────────────────────
//  RECHERCHE
// ─────────────────────────────────────────────

/// Recherche de clients
final class CustomerSearch extends CustomerEvent {
  const CustomerSearch(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

// ─────────────────────────────────────────────
//  CRUD
// ─────────────────────────────────────────────

/// Création d'un client
final class CustomerCreate extends CustomerEvent {
  const CustomerCreate(this.customer);

  final Customer customer;

  @override
  List<Object?> get props => [customer];
}

/// Mise à jour d'un client
final class CustomerUpdate extends CustomerEvent {
  const CustomerUpdate(this.customer);

  final Customer customer;

  @override
  List<Object?> get props => [customer];
}

/// Suppression d'un client
final class CustomerDelete extends CustomerEvent {
  const CustomerDelete(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
