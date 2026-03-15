part of 'expense_bloc.dart';

// ─────────────────────────────────────────────
//  EXPENSE EVENTS
// ─────────────────────────────────────────────

sealed class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

/// Chargement initial de toutes les dépenses
final class ExpenseInit extends ExpenseEvent {
  const ExpenseInit();
}

/// Création d'une nouvelle dépense
final class ExpenseStore extends ExpenseEvent {
  const ExpenseStore({required this.amount, required this.description});

  final int amount;
  final String description;

  @override
  List<Object?> get props => [amount, description];
}

/// Mise à jour d'une dépense existante
final class ExpenseUpdate extends ExpenseEvent {
  const ExpenseUpdate(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}

/// Suppression d'une dépense
final class ExpenseDelete extends ExpenseEvent {
  const ExpenseDelete(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Export Excel de la liste courante
final class ExpenseExportToExcel extends ExpenseEvent {
  const ExpenseExportToExcel();
}

/// Chargement du résumé des dépenses
final class ExpenseGetSummary extends ExpenseEvent {
  const ExpenseGetSummary();
}

/// Recherche par description (filtrage en mémoire)
final class ExpenseSearch extends ExpenseEvent {
  const ExpenseSearch(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Filtre par période (filtrage en mémoire)
final class ExpenseFilterPeriod extends ExpenseEvent {
  const ExpenseFilterPeriod(this.period);

  final ExpensePeriod period;

  @override
  List<Object?> get props => [period];
}

enum ExpensePeriod { all, today, week, month }
