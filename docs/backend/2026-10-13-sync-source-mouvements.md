# Synchronisation — source des mouvements de stock

**Date :** 2026-10-13
**Destinataire :** équipe backend (API Mepov)
**Endpoint concerné :** `POST /sync`
**Côté application :** schéma SQLite v13, commit `3ff3cd7`
**En lien avec :** votre document `docs/2026-10-09-spec-api-postes.md`, section 6.2 (stock calculé côté serveur)

## Contexte

Un mouvement de stock peut être saisi à la main depuis la fiche d'un produit, ou créé automatiquement par une
vente, un remboursement ou un transfert. Jusqu'ici, rien ne permettait de les distinguer : les mouvements
automatiques pouvaient être modifiés à la main, ce qui les désynchronisait de leur vente ou de leur transfert.

L'application enregistre donc désormais la **source** de chaque mouvement, dans une nouvelle colonne
`movements.source`.

## Ce qui change dans le payload

### `movements` : nouveau champ `source`

| Champ | Type | Obligatoire | Valeurs |
|---|---|---|---|
| `source` | string | **oui**, jamais `null` | `manual`, `sale`, `refund`, `transfer` |

| Valeur | Créé par | Particularités |
|---|---|---|
| `manual` | saisie depuis la fiche produit | seul type modifiable dans l'application |
| `sale` | une vente | `type = stock_out`, `reason = "vente #<id de la vente>"` |
| `refund` | un remboursement | `type = stock_in`, `reason = "remboursement #<id de la vente refund>"` |
| `transfer` | un transfert envoyé ou reçu | envoyé : `stock_out` avec `destination` ; reçu : `stock_in` avec `origin` ; `reason` vide |

Exemple de ligne :

```json
{
  "id": "9b2e…",
  "product_id": "4c1a…",
  "type": "stock_out",
  "quantity": 2,
  "origin": null,
  "destination": null,
  "reason": "vente #3f9c2a1b-0000-4000-8000-123456789abc",
  "created_at": "2026-10-13T10:12:44.118",
  "source": "sale"
}
```

### Mouvements déjà synchronisés

À la mise à jour, l'application déduit la source des mouvements existants, puis les renvoie avec ce champ
lors de la synchronisation suivante, comme tout le contenu de la table :

- `reason` commençant par `vente #` → `sale` ;
- `reason` commençant par `remboursement #` → `refund` ;
- `reason` vide, avec seulement une origine (`stock_in`) ou seulement une destination (`stock_out`) →
  `transfer` ;
- tout le reste → `manual`.

## Ce qu'on attend du backend

1. **Stocker** `movements.source`. Pour les mouvements déjà en base, `manual` par défaut : ils seront mis à
   jour à la synchronisation suivante de chaque poste.
2. **Valider** les valeurs : `manual`, `sale`, `refund` ou `transfer`. Une valeur absente (ancienne version
   de l'application) vaut `manual`.
3. **Mettre à jour** `source` sur les lignes existantes, puisque le payload est un instantané complet.

Comme le serveur ignore les champs inconnus (votre section 1), l'ordre de déploiement est libre.

## Règles de stock à connaître (section 6.2 de votre document)

Si le stock est calculé côté serveur à partir des mouvements, il doit suivre les mêmes règles que
l'application :

- **`adjustment` fixe le stock, ce n'est pas un écart.** `quantity` est le nouveau stock (0 compris), pas
  une quantité à ajouter ou à retirer.
- **Le stock peut être négatif.** Un transfert envoyé retire toute la quantité envoyée, même si le stock
  restant a baissé entre l'envoi et le décompte (transfert mis en file hors ligne). Le négatif signale
  l'écart, corrigé ensuite par un ajustement.
- **Une sortie manuelle ne dépasse jamais le stock** : l'application la refuse avant de l'enregistrer.
- **Les autres sources ne sont pas modifiées après coup** : seul un mouvement `manual` peut changer, et
  seulement son origine, sa destination et son motif (ni le type, ni la quantité).

## Critères d'acceptation

- Un `POST /sync` contenant `movements[].source = "transfer"` répond 200, et la valeur est relue côté
  serveur.
- Un mouvement existant renvoyé avec une autre `source` est mis à jour.
- Une valeur hors liste (ex. `"inventory"`) est refusée avec un 422 sur `movements.N.source`.
- Un payload d'une version précédente, sans `source`, reste accepté (valeur `manual`).
