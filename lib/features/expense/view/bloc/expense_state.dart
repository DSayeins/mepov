part of 'expense_bloc.dart';

// ─────────────────────────────────────────────
//  EXPENSE STATES
// ─────────────────────────────────────────────

sealed class ExpenseState extends Equatable {
  const ExpenseState();

  @override
  List<Object?> get props => [];
}

/// État initial
final class ExpenseInitial extends ExpenseState {
  const ExpenseInitial();
}

/// Chargement de la liste en cours
final class ExpenseLoading extends ExpenseState {
  const ExpenseLoading();
}

/// Liste chargée (inclut les résultats de recherche)
final class ExpenseLoaded extends ExpenseState {
  const ExpenseLoaded(this.expenses);

  final List<Expense> expenses;

  @override
  List<Object?> get props => [expenses];
}

/// Opération (store / update) en cours
final class ExpenseProcessing extends ExpenseState {
  const ExpenseProcessing();
}

/// Opération réussie
final class ExpenseSuccess extends ExpenseState {
  const ExpenseSuccess();
}

/// Export Excel réussi
final class ExpenseExportSuccess extends ExpenseState {
  const ExpenseExportSuccess();
}

/// Chargement du résumé en cours
final class ExpenseSummaryLoading extends ExpenseState {
  const ExpenseSummaryLoading();
}

/// Résumé chargé
final class ExpenseSummaryLoaded extends ExpenseState {
  const ExpenseSummaryLoaded(this.summary);

  final List<ExpenseSummary> summary;

  @override
  List<Object?> get props => [summary];
}

/// Erreur
final class ExpenseError extends ExpenseState {
  const ExpenseError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
