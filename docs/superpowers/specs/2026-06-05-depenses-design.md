# Dépenses — Design Spec
**Date :** 2026-06-05
**Statut :** approuvé

---

## Contexte

Feature CRUD pour les dépenses de boutique. La route `/expenses` existe mais pointe sur `Placeholder()`. Le pattern suit exactement `client/` (tableau + dialog formulaire, parts Flutter).

---

## Modèle

```dart
class Expense {
  final int id;
  final int shopId;
  final int amount;
  final String description;
  final String category;   // texte libre
  final DateTime date;
}
```

DTO d'écriture :

```dart
class ExpenseDto {
  final int amount;
  final String description;
  final String category;
  final DateTime date;
}
```

---

## Architecture

```
ExpenseRemoteDatasource     ← GET /expenses/all, POST /expenses/store,
                               PUT /expenses/{id}/update, DELETE /expenses/{id}/destroy
ExpenseLocalDatasource      ← SQLite, table `expenses` (cache lecture)
ExpenseRepository (contrat)
ExpenseRepositoryImpl       ← remote first, fallback local en lecture
GetExpenses                 ← use case liste
CreateExpense               ← use case création
UpdateExpense               ← use case modification
DeleteExpense               ← use case suppression
ExpenseBloc
ExpenseScreen               ← parts: expense_table.dart + expense_form_dialog.dart
ExpenseModule               ← DI
```

**Fichiers à créer :**

| Fichier |
|---------|
| `lib/cores/models/expense.dart` |
| `lib/cores/dtos/expense_dto.dart` |
| `lib/features/expense/data/datasource/expense_remote_datasource.dart` |
| `lib/features/expense/data/datasource/expense_local_datasource.dart` |
| `lib/features/expense/domain/repository/expense_repository.dart` |
| `lib/features/expense/data/repository/expense_repository_impl.dart` |
| `lib/features/expense/domain/usecases/get_expenses.dart` |
| `lib/features/expense/domain/usecases/create_expense.dart` |
| `lib/features/expense/domain/usecases/update_expense.dart` |
| `lib/features/expense/domain/usecases/delete_expense.dart` |
| `lib/features/expense/presentation/bloc/expense_bloc.dart` |
| `lib/features/expense/presentation/bloc/expense_event.dart` |
| `lib/features/expense/presentation/bloc/expense_state.dart` |
| `lib/features/expense/presentation/views/expense_screen.dart` |
| `lib/features/expense/presentation/views/expense_table.dart` |
| `lib/features/expense/presentation/views/expense_form_dialog.dart` |
| `lib/cores/di/modules/expense_module.dart` |

**Fichiers à modifier :**

| Fichier | Changement |
|---------|------------|
| `lib/cores/network/api_endpoints.dart` | Ajouter endpoints expense |
| `lib/cores/helpers/app_texts.dart` | Ajouter clés manquantes |
| `lib/cores/services/local_database_service.dart` | Ajouter table `expenses` |
| `lib/cores/di/service_locator.dart` | Appeler `registerExpense` |
| `lib/cores/router/app_router.dart` | Remplacer `Placeholder` par `ExpenseScreen` |

---

## États BLoC

```
ExpenseInitial
ExpenseLoading
ExpenseLoaded(List<Expense> expenses)
ExpenseFailure(String message)
```

**Événements :**

```
LoadExpensesRequested
CreateExpenseRequested(ExpenseDto dto)
UpdateExpenseRequested(int id, ExpenseDto dto)
DeleteExpenseRequested(int id)
```

---

## Layout de la vue

Structure identique à `ClientScreen` — `expense_screen.dart` comme point d'entrée avec deux `part` :

### `expense_table.dart`
- Header : titre "Dépenses" + sous-titre compteur + bouton `[+ Nouvelle]` + `[↺]`
- `AppTable<Expense>` avec colonnes :
  - Date (flex 2)
  - Description (flex 3)
  - Catégorie (flex 2)
  - Montant (flex 2, style `amount`)
  - Actions : ✏️ modifier, 🗑 supprimer

### `expense_form_dialog.dart`
- Dialog largeur 460
- Champs : `description` (texte), `category` (texte libre), `amount` (numérique, `CurrencyInputFormatter`), `date` (texte, `DateInputFormatter`)
- Titre dynamique : "Nouvelle dépense" ou "Modifier la dépense"
- Bouton confirmer avec spinner (`ExpenseLoading`)
- Ferme et recharge la liste sur succès

---

## Gestion d'erreurs

- Échec réseau en lecture → fallback SQLite local
- Échec réseau en écriture → `ExpenseFailure` → snackbar rouge
- Succès création/modification/suppression → snackbar verte + `LoadExpensesRequested`

---

## Table SQLite

```sql
CREATE TABLE expenses (
  id          INTEGER PRIMARY KEY,
  shop_id     INTEGER NOT NULL,
  amount      INTEGER NOT NULL,
  description TEXT    NOT NULL,
  category    TEXT    NOT NULL,
  date        TEXT    NOT NULL
);
```

---

## AppTexts à ajouter

```dart
expenseCategory       = 'Catégorie'
expenseDate           = 'Date'
expenseNew            = 'Nouvelle dépense'
expenseEdit           = 'Modifier la dépense'
expenseDeleteConfirm  = 'Voulez-vous supprimer cette dépense ?'
expenseEmpty          = 'Aucune dépense'
expenseEmptySubtitle  = 'Enregistrez votre première dépense'
```
