part of 'credit_bloc.dart';

// ─────────────────────────────────────────────
//  CREDIT STATES
//  États pour la gestion des crédits
// ─────────────────────────────────────────────

sealed class CreditState extends Equatable {
  const CreditState();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────
//  INITIAL
// ─────────────────────────────────────────────

/// État initial
final class CreditInitial extends CreditState {
  const CreditInitial();
}

// ─────────────────────────────────────────────
//  CHARGEMENT
// ─────────────────────────────────────────────

/// Chargement en cours
final class CreditLoading extends CreditState {
  const CreditLoading();
}

/// Crédits chargés
final class CreditLoaded extends CreditState {
  const CreditLoaded({required this.credits});

  final List<CreditData> credits;

  @override
  List<Object?> get props => [credits];
}

// ─────────────────────────────────────────────
//  TRAITEMENT
// ─────────────────────────────────────────────

/// Traitement en cours
final class CreditProcessing extends CreditState {
  const CreditProcessing();
}

// ─────────────────────────────────────────────
//  PAIEMENTS
// ─────────────────────────────────────────────

/// Chargement des paiements
final class CreditPaymentsLoading extends CreditState {
  const CreditPaymentsLoading();
}

/// Paiements chargés
final class CreditPaymentsLoaded extends CreditState {
  const CreditPaymentsLoaded({required this.credit, required this.payments});

  final CreditData credit;
  final List<Payment> payments;

  @override
  List<Object?> get props => [credit, payments];
}

/// Paiement ajouté
final class CreditPaymentAdded extends CreditState {
  const CreditPaymentAdded();
}

// ─────────────────────────────────────────────
//  EXPORT
// ─────────────────────────────────────────────

/// Export en cours
final class CreditExporting extends CreditState {
  const CreditExporting();
}

/// Export réussi
final class CreditExported extends CreditState {
  const CreditExported();
}

// ─────────────────────────────────────────────
//  ERREUR
// ─────────────────────────────────────────────

/// Erreur
final class CreditError extends CreditState {
  const CreditError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
