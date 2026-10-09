# Synchronisation — mode de paiement des dépenses et des ventes

**Date :** 2026-10-09
**Destinataire :** équipe backend (API Mepov)
**Endpoint concerné :** `POST /sync`
**Côté application :** schéma SQLite v12, commits `cf9f186` et `93a89c4`

## Contexte

L'application calcule les **espèces attendues en caisse**. Jusqu'ici, elle supposait que toutes les dépenses
et tous les remboursements étaient payés en espèces. Ce n'est pas le cas en magasin : une dépense ou un
remboursement peut être payé par carte ou par mobile money.

L'application enregistre donc désormais le mode de paiement :

1. **des dépenses**, y compris les remboursements : nouvelle colonne `expenses.payment_method` ;
2. **des ventes** : la colonne `sales.payment_method` existait déjà dans le payload, mais elle était toujours
   `null` à cause d'un bug, corrigé.

## Ce qui change dans le payload

Rappel : à chaque synchronisation, l'application envoie **le contenu complet** des tables `products`,
`expenses`, `clients`, `sales`, `sale_items`, `movements` et `payments`, sous forme de listes de lignes.

### `expenses` : nouveau champ `payment_method`

| Champ | Type | Obligatoire | Valeurs |
|---|---|---|---|
| `payment_method` | string | **oui**, jamais `null` | `cash`, `card`, `nita`, `amana`, `wave` |

- Les dépenses créées **avant** cette version arrivent avec `"cash"` (valeur par défaut de la migration locale).
- Un remboursement est une dépense avec `sale_id` renseigné et `category = "Remboursement"`. Son
  `payment_method` est le mode choisi par le caissier au moment du remboursement.

Exemple de ligne :

```json
{
  "id": "6f1c…",
  "amount": 2000,
  "description": "Taxi livraison",
  "category": "Transport",
  "created_at": "2026-10-09T11:24:03.512",
  "sale_id": null,
  "payment_method": "wave"
}
```

### `sales` : `payment_method` désormais renseigné

| Type de vente (`type`) | `payment_method` |
|---|---|
| `sale` (vente au comptant) | mode choisi à l'encaissement |
| `credit` (vente à crédit) | `null` : les règlements sont dans `payments` |
| `refund` (remboursement) | mode du remboursement, identique à celui de la dépense liée |

Les ventes enregistrées **avant** cette version restent à `null`. Pour elles, la source fiable est la
table `payments`.

## Ce qu'on attend du backend

1. **Accepter** le champ `expenses.payment_method` sans rejeter le payload.
2. **Le stocker** : ajouter la colonne côté serveur. Pour les dépenses déjà en base, prendre `cash` par défaut,
   ce qui correspond au comportement de l'application.
3. **Valider** les valeurs : `cash`, `card`, `nita`, `amana` ou `wave`. Toute autre valeur doit être refusée.
4. **Mettre à jour** `payment_method` sur les lignes existantes. Le payload étant un instantané complet,
   une dépense déjà connue revient à chaque synchronisation avec son mode à jour, par exemple après une
   modification dans l'application.
5. **Stocker `sales.payment_method`** s'il ne l'est pas déjà, en acceptant `null`.

## Points d'attention

- **Ordre de déploiement.** Le serveur doit accepter le nouveau champ **avant** que les postes soient mis à
  jour. Une réponse 4xx compte comme un échec définitif pour ce passage : l'application ne l'affiche pas à
  l'utilisateur et renverra le même payload au passage suivant. La synchronisation resterait bloquée tant
  que le serveur refuse le champ.
- **Codes de réponse lus par l'application :** 2xx = succès ; 5xx ou absence de réponse = nouvel essai ;
  4xx = échec.
- **Calculs serveur.** Si le serveur calcule des soldes d'espèces (rapports, tableau de bord web), il doit
  appliquer la même règle que l'application :
  `espèces attendues = paiements en cash − dépenses en cash − remboursements en cash`.

## Questions pour le backend

1. Aujourd'hui, un champ inconnu dans une ligne du payload est-il ignoré ou rejeté ?
2. `sales.payment_method` est-il déjà stocké côté serveur ?
3. Faut-il un champ de version de schéma dans le payload pour gérer des postes à des versions différentes ?

## Critères d'acceptation

- Un `POST /sync` contenant `expenses[].payment_method = "wave"` répond 2xx et la valeur est relue côté serveur.
- Une dépense existante renvoyée avec un autre `payment_method` est mise à jour.
- Une valeur hors liste (ex. `"cheque"`) est refusée avec un 4xx explicite.
- Un payload d'une version précédente de l'application, sans `payment_method` sur les dépenses, reste
  accepté pendant la transition (valeur `cash` par défaut).
