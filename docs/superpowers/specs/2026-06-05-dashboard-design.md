# Dashboard — Design Spec
**Date :** 2026-06-05
**Statut :** approuvé

---

## Contexte

Écran d'accueil de l'application POS Mepov (desktop Windows). Il donne une vue d'ensemble de l'activité **du jour** via des cartes de statistiques et deux listes. La route `/home` existe déjà mais n'est pas implémentée.

---

## Périmètre

- Période fixe : **aujourd'hui** (pas de sélecteur de période)
- Affichage du CA conditionné par le rôle utilisateur — **reporté à une itération ultérieure**, affiché sans condition pour l'instant
- Données provenant d'un endpoint unique `/dashboard`

---

## Architecture

Suit le pattern Clean Architecture en place :

```
DashboardRemoteDatasource     ← GET /dashboard
DashboardRepository (contrat)
DashboardRepositoryImpl
GetDashboard (use case)       ← appelle le repo
DashboardBloc                 ← charge au init, émet DashboardLoaded
DashboardScreen               ← BlocProvider → _DashboardView
DashboardModule               ← enregistré dans service_locator.dart
```

Fichiers :
- `lib/features/dashboard/data/datasource/dashboard_remote_datasource.dart`
- `lib/features/dashboard/data/repository/dashboard_repository_impl.dart`
- `lib/features/dashboard/domain/repository/dashboard_repository.dart`
- `lib/features/dashboard/domain/usecases/get_dashboard.dart`
- `lib/features/dashboard/presentation/bloc/dashboard_bloc.dart` (+ event + state)
- `lib/features/dashboard/presentation/views/dashboard_screen.dart`
- `lib/cores/di/modules/dashboard_module.dart`

---

## Modèle de données

```dart
class DashboardData extends Equatable {
  final int salesCount;       // nombre de ventes du jour
  final int clientsCount;     // clients servis aujourd'hui
  final int ca;               // chiffre d'affaires du jour
  final int totalEncaisse;    // total encaissé (tous moyens de paiement)
  final int creditsCount;     // clients avec crédit en attente
  final int creditsAmount;    // montant total des crédits en attente
  final int lowStockCount;    // produits en alerte stock faible
  final List<TopProduct> topProducts;  // top 5 produits du jour
  final List<Sale> recentSales;        // 5 dernières ventes du jour
}

class TopProduct extends Equatable {
  final String productName;
  final int quantitySold;
}
```

`Sale` est le modèle existant (`lib/cores/models/sale.dart`).

---

## États BLoC

```
DashboardInitial
DashboardLoading
DashboardLoaded(DashboardData data)
DashboardFailure(String message)
```

Événement unique : `LoadDashboardRequested`.

---

## Layout de la vue

```
┌─ Header ─────────────────────────────────────────────────┐
│  "Tableau de bord"   "Aujourd'hui, dd MMMM yyyy"  [↺]   │
├─ Rangée 1 : stats principales (4 cartes) ────────────────┤
│  [Ventes du jour]  [Clients]  [CA]  [Total encaissé]     │
├─ Rangée 2 : stats secondaires (3 cartes) ────────────────┤
│  [Crédits en attente — nb]  [Crédits — montant]  [Stock] │
├─ Section listes (2 colonnes) ────────────────────────────┤
│  Top 5 produits          │  5 dernières ventes           │
│  (nom + quantité)        │  (date, client, total, type)  │
└──────────────────────────────────────────────────────────┘
```

### Cartes stats

Chaque carte affiche :
- Label (en lettres majuscules, style muted)
- Valeur principale (style `amount` ou `h2`)
- Icône décorative

Couleurs : `accent` pour ventes/CA, `success` pour encaissé, `warning` pour crédits, `danger` pour stock faible.

### Listes

- **Top produits** : tableau simple — produit + badge quantité. Trié par quantité décroissante.
- **Dernières ventes** : tableau avec colonnes heure, total, type (`_TypeBadge` existant), statut (`_StatusBadge` existant).

Les deux listes sont dans des containers `AppColors.bgSurface` avec bordure et coins arrondis, identiques aux `AppTable` existants.

---

## Gestion d'erreurs

- Échec API → état `DashboardFailure` → message centré avec bouton "Réessayer"
- Loading → squelette ou `CircularProgressIndicator` centré

---

## Ce qui est reporté

- Conditionnement CA/Total encaissé par rôle utilisateur
- Filtres de période
