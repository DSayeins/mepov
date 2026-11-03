# Synchronisation — prix d'achat des articles

**Date :** 2026-11-03
**Destinataire :** équipe backend (API Mepov)
**Endpoint concerné :** `POST /sync`
**Côté application :** schéma SQLite v20, commit `0089697`

## Contexte

L'onglet « Statistiques » des articles affichait une « Valeur du stock » calculée au prix de vente, qui
laissait croire à une valeur comptable. L'application enregistre désormais un **prix d'achat unitaire,
facultatif**, dans une nouvelle colonne `products.purchase_price`, pour calculer la valeur du stock au prix
d'achat (et, plus tard, la marge par article).

Aujourd'hui, le serveur ignore ce champ : `SyncPayloadValidator` ne garde que les champs connus. Il n'y a
donc aucune erreur de synchronisation, mais le prix d'achat reste sur le poste : il n'est ni sauvegardé côté
serveur, ni visible dans l'interface web.

## Ce qui change dans le payload

### `products` : nouveau champ `purchase_price`

| Champ | Type | Obligatoire | Valeurs |
|---|---|---|---|
| `purchase_price` | integer (XOF) | non, peut être `null` | `null` (non saisi) ou entier ≥ 0 |

Exemple de ligne :

```json
{
  "id": "4c1a…",
  "name": "Riz 5 kg",
  "price": 4500,
  "purchase_price": 3800,
  "quantity": 12,
  "alert_threshold": 3,
  "description": null,
  "barcode": "6111234567890",
  "created_at": "2026-10-01T09:00:00.000",
  "deleted_at": null
}
```

### Articles déjà synchronisés

À la mise à jour, les articles existants ont `purchase_price = null`. Ils sont renvoyés à chaque
synchronisation, comme tout le contenu de la table, avec la valeur saisie ensuite.

## Ce qu'on attend du backend

1. **Stocker** `products.purchase_price` : colonne entière non signée, **nullable**, `null` par défaut pour les
   articles déjà en base.
2. **Valider** : `['sometimes', 'nullable', 'integer', 'min:0']`. Absent (ancienne version de
   l'application) : la valeur en base ne change pas, comme pour `deleted_at`.
3. **Mettre à jour** `purchase_price` sur les lignes existantes, puisque le payload est un instantané
   complet : l'ajouter aux colonnes mises à jour par l'upsert des produits (`SyncService`), en traitant à
   part les lignes qui ne l'envoient pas (même principe que `upsertWithDeletedAt`).

Comme le serveur ignore les champs inconnus, l'ordre de déploiement est libre.

## Critères d'acceptation

- Un `POST /sync` contenant `products[].purchase_price = 3800` répond 200, et la valeur est relue côté
  serveur.
- `purchase_price = null` est accepté et efface une valeur précédente.
- Une valeur négative ou non entière est refusée avec un 422 sur `products.N.purchase_price`.
- Un payload d'une version précédente, sans `purchase_price`, reste accepté et ne modifie pas la valeur en
  base.
