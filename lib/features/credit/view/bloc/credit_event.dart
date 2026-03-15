part of 'credit_bloc.dart';

// ─────────────────────────────────────────────
//  CREDIT EVENTS
//  Événements pour la gestion des crédits
// ─────────────────────────────────────────────

sealed class CreditEvent extends Equatable {
  const CreditEvent();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIALISATION & CHARGEMENT
// ─────────────────────────────────────────────

/// Initialisation du bloc
final class CreditInit extends CreditEvent {
  const CreditInit();
}

/// Chargement des crédits
final class CreditLoadCredits extends CreditEvent {
  const CreditLoadCredits();
}

/// Rafraîchissement des données
final class CreditRefresh extends CreditEvent {
  const CreditRefresh();
}

// ─────────────────────────────────────────────
//  RECHERCHE
// ─────────────────────────────────────────────

/// Recherche de crédits
final class CreditSearch extends CreditEvent {
  const CreditSearch(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

// ─────────────────────────────────────────────
//  PAIEMENTS
// ─────────────────────────────────────────────

/// Chargement des paiements d'un crédit
final class CreditLoadPayments extends CreditEvent {
  const CreditLoadPayments(this.creditId);

  final int creditId;

  @override
  List<Object?> get props => [creditId];
}

/// Ajout d'un paiement
final class CreditAddPayment extends CreditEvent {
  const CreditAddPayment(this.payment);

  final Payment payment;

  @override
  List<Object?> get props => [payment];
}

// ─────────────────────────────────────────────
//  EXPORTS
// ─────────────────────────────────────────────

/// Export des crédits
final class CreditExport extends CreditEvent {
  const CreditExport(this.credits);

  final List<CreditData> credits;

  @override
  List<Object?> get props => [credits];
}

/// Export des paiements d'un crédit
final class CreditExportPayments extends CreditEvent {
  const CreditExportPayments(this.credit, this.payments);

  final CreditData credit;
  final List<Payment> payments;

  @override
  List<Object?> get props => [credit, payments];
}
