# Feature Mouvements de stock

## Vue d'ensemble

Historique des mouvements de stock d'un produit, ouvert depuis la liste des produits
(`/products/:id/movements`). Chaque mouvement met à jour le stock du produit.

- **Entrée** : ajoute la quantité au stock.
- **Sortie** : retire la quantité ; refusée si elle dépasse le stock disponible.
- **Ajustement** : fixe le nouveau stock (inventaire) ; 0 est accepté.

Les mouvements ne se suppriment pas : l'historique est conservé. Un produit qui a des mouvements ne
peut pas être supprimé.

## Origine des mouvements

`Movement.source` (`MovementSource`) indique qui a créé le mouvement :

| Source | Créé par | Modifiable |
|--------|----------|------------|
| `manual` | le formulaire de cet écran | oui (origine, destination, motif) |
| `sale` | une vente | non |
| `refund` | un remboursement | non |
| `transfer` | un transfert entre boutiques | non |
| `unknown` | valeur inconnue de cette version (lecture seule) | non |

Le motif des ventes et remboursements est affiché sous forme courte (« Vente #3f9c2a1b »).

## Architecture

```
cores/models/movement.dart          Movement, MovementType (label), MovementSource

features/movement/
  data/
    datasource/movement_local_datasource.dart   SQLite (table movements)
    repository/movement_repository_impl.dart    erreurs → Failure, complément boutique active
    service/movement_export_service.dart        export Excel
  domain/
    repository/movement_repository.dart
    usecases/   get_movements_by_product, create_movement, update_movement, export_movements
  presentation/
    bloc/       movement_bloc.dart (+ event, state en part)
    views/      movement_screen.dart (+ parts : header, list, tile, form_dialog, type_style)
```

DI : `cores/di/modules/movement_module.dart` (`registerMovement`).

## Données

Table `movements` : `id` (TEXT), `product_id`, `type` (`stock_in`, `stock_out`, `adjustment`),
`quantity` (toujours positive, le sens est donné par le type), `origin`, `destination`, `reason`,
`created_at`, `source`.

`MovementLocalDatasource` :

- `getByProduct(productId)` : du plus récent au plus ancien.
- `create(movement)` : dans une transaction, vérifie le stock pour une sortie
  (`InsufficientStockException`, rien n'est écrit), insère le mouvement et met à jour le stock.
- `update(movement)` : n'écrit que l'origine, la destination et le motif. Le type et la quantité,
  déjà appliqués au stock, ne sont jamais réécrits.
- `getActiveShop()` : boutique active, pour compléter origine et destination.

`MovementRepositoryImpl` :

- Erreur SQLite → `DatabaseFailure` ; stock insuffisant → `ValidationFailure` avec le stock
  disponible ; échec d'export → `UnknownFailure`.
- Complète avec la boutique active les champs laissés vides, sans jamais remplacer une saisie :
  destination d'une entrée, origine d'une sortie, les deux pour un ajustement.

## BLoC

| Event | Effet |
|-------|-------|
| `LoadMovementsRequested(productId)` | `MovementLoading` → `MovementLoaded(movements)` ou `MovementFailure` |
| `CreateMovementRequested(movement)` | `MovementProcessing` → journal + rechargement, ou `MovementFailure` |
| `UpdateMovementRequested(movement)` | idem |
| `ExportMovementsRequested(productName, movements)` | `MovementExporting` → `MovementExported` ou `MovementFailure` |

Création et modification sont journalisées (`ActivityAction.movementCreated` / `movementUpdated`).

## Écran

- **En-tête** : retour, nom et stock actuel du produit (via `ProductBloc`), nombre de mouvements,
  puces par type, export, rafraîchir, nouveau mouvement.
- **Liste** (`AppTable`) : type, quantité signée (+, −, =), détails (origine → destination, motif),
  date. Bouton de modification sur les seuls mouvements manuels.
- **Formulaire** : type (verrouillé en modification), quantité (création seulement, sortie limitée au
  stock connu), origine (inactive pour une sortie), destination (inactive pour une entrée), motif.
- Après une création ou une modification réussie, les produits sont rechargés (stock à jour dans
  l'en-tête et pour la limite du formulaire). Ils le sont aussi en quittant l'écran (`onExit` de la
  route).
- Erreurs : au premier chargement, message au centre avec « Réessayer » ; ensuite, la liste reste
  affichée et l'erreur est notifiée.
- Couleurs et icônes par type : extension `_MovementTypeStyle` (`movement_type_style.dart`).
- Accessible au clavier : retour et choix du type (Tab, Entrée ou Espace).

## Tests

`test/features/movement/` : datasource (SQLite réel), repository, BLoC et écran.
