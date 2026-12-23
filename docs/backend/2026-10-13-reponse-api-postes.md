# API Mepov — changements pour l'application de caisse

**Date :** 2026-10-09 (mis à jour le 2026-10-13 : sections 4.5 et 7)
**Destinataire :** équipe app (application de caisse)
**Émetteur :** équipe backend
**Base :** `/api`, authentification par token Sanctum (`Authorization: Bearer <token>`)

Ce document décrit ce qui change côté serveur et ce que l'application doit adapter. La plupart des changements corrigent des failles de sécurité ou d'intégrité trouvées lors d'un audit du backend.

## En bref

| Sujet | Impact pour l'app | Action |
|---|---|---|
| Mode de paiement des dépenses et des ventes | Votre demande du 2026-10-09 est en place | Aucune, vous pouvez déployer |
| Source des mouvements, stock négatif | Votre demande du 2026-10-13 est en place (section 4.5) | Aucune, vous pouvez déployer |
| Transferts | La boutique est déduite du compte ; nouveau champ `to_shop_id` ; nouvelle route `GET /api/shops` (section 7) | **À adapter** |
| Connexion | Limitée à 5 tentatives par minute (réponse 429) | **À gérer** |
| Tokens | Supprimés après 90 jours **sans utilisation** (réponse 401) | **À gérer** |
| Synchronisation | Lignes d'autres boutiques ignorées, erreurs 500 sans détail technique | À connaître |
| Interface web | Réservée aux administrateurs : un caissier ne peut plus s'y connecter | À communiquer aux utilisateurs |
| Suppressions logiques | `deleted_at` en place, format confirmé le 2026-10-13 (section 7.2) | Aucune, vous pouvez déployer |
| Synchronisation incrémentale, stock calculé côté serveur | Reportés, d'un commun accord (section 7) | Aucune |

## 1. Mode de paiement (réponse à votre document du 2026-10-09)

Tout ce que demandait `docs/2026-10-09-sync-mode-de-paiement.md` est en place :

- `expenses[].payment_method` est validé (`cash`, `card`, `nita`, `amana`, `wave`), stocké et mis à jour à chaque synchronisation.
- Une valeur hors liste, ou `null`, est refusée avec une erreur 422.
- Un payload d'une ancienne version, sans ce champ, reste accepté : la dépense est enregistrée en `cash`.
- `expenses[].sale_id` est stocké : un remboursement reste relié à sa vente.
- `sales[].payment_method` est stocké, et `null` est accepté.

Réponses à vos questions :

1. **Un champ inconnu est-il rejeté ?** Non, il est ignoré. Le serveur peut donc être déployé avant ou après l'application.
2. **`sales.payment_method` était-il stocké ?** Non, la colonne avait été supprimée en juin. Elle est rétablie.
3. **Faut-il une version de schéma dans le payload ?** Pas pour ce changement. On en reparlera avec la synchronisation incrémentale (section 6).

## 2. Transferts

### Ce qui change

Avant, le poste déclarait sa propre boutique dans un paramètre, et le serveur le croyait. N'importe quel compte pouvait donc lire, créer ou acquitter les transferts de n'importe quelle boutique. Désormais :

- **La boutique est celle du compte connecté.** Le paramètre `shop` est ignoré sur toutes les routes de transfert.
- **`from_shop` est imposé** : c'est toujours la boutique du compte. Une valeur envoyée par le poste est ignorée.
- **La destination se désigne par son identifiant**, avec le nouveau champ `to_shop_id`. `to_shop`, par le nom, reste accepté pour ne pas casser les versions actuelles, mais il sera retiré à terme.
- **Les transferts sont reliés aux boutiques par leur identifiant.** Renommer une boutique ne casse plus ses transferts en attente.
- **Un compte doit être rattaché à une boutique.** Sans boutique, toutes les routes de transfert répondent 403.

### `POST /api/transfers/store`

Requête :

```json
{
  "to_shop_id": "01a122a8-109b-715f-b13c-b5572811d505",
  "product_name": "Savon",
  "quantity": 2
}
```

| Champ | Type | Obligatoire | Remarque |
|---|---|---|---|
| `to_shop_id` | uuid | oui, sauf si `to_shop` est fourni | **Recommandé** |
| `to_shop` | string | oui, sauf si `to_shop_id` est fourni | Nom de la boutique. Ancien format, à abandonner |
| `product_name` | string | oui | |
| `quantity` | entier ≥ 1 | oui | |

Réponse **201** :

```json
{
  "success": true,
  "message": "Transfert créé avec succès.",
  "data": {
    "id": 1,
    "from_shop_id": "01a122a8-1096-7266-9f7a-8d892bfadc00",
    "from_shop": "Boutique A",
    "to_shop_id": "01a122a8-109b-715f-b13c-b5572811d505",
    "to_shop": "Boutique B",
    "product_name": "Savon",
    "quantity": 2,
    "created_at": "2026-10-09T21:53:22.000000Z",
    "updated_at": "2026-10-09T21:53:22.000000Z"
  }
}
```

`status` n'apparaît pas dans cette réponse : un transfert créé est toujours `pending`.

Réponse **422**, si la destination est introuvable, ambiguë ou identique à la boutique du compte :

```json
{
  "success": false,
  "message": "Boutique de destination introuvable.",
  "errors": { "to_shop": ["Boutique de destination introuvable."] }
}
```

Messages possibles :

- « Boutique de destination introuvable. » ;
- « Plusieurs boutiques portent ce nom : précisez to_shop_id. » ;
- « La boutique de destination doit être différente de la vôtre. »

Le champ en erreur est `to_shop_id` quand un identifiant inconnu a été envoyé, et `to_shop` dans tous les autres cas, y compris « même boutique » avec `to_shop_id`. Les messages suivent la langue du compte (fr, en, ar).

### `GET /api/transfers/pending`

Liste les transferts `pending` **destinés à la boutique du compte**, du plus récent au plus ancien. Aucun paramètre. Chaque élément a le même format que la réponse de création, avec en plus `status`.

### `PATCH /api/transfers/{id}/acknowledge`

Acquitte un transfert destiné à la boutique du compte. Aucun paramètre.

| Code | Cas |
|---|---|
| 200 | Transfert acquitté (`data` contient le transfert) |
| 404 | Transfert inexistant, destiné à une autre boutique, ou déjà acquitté |

### À prévoir côté app

- Arrêter d'envoyer `shop` et `from_shop`.
- Envoyer `to_shop_id` plutôt que `to_shop`.
- Gérer le 422 sur la destination.

**Point ouvert :** il n'existe aujourd'hui aucune route pour lister les boutiques, et donc récupérer les `to_shop_id`. Dites-nous comment l'application choisit la boutique de destination (liste, saisie, scan…). On ajoutera la route qui convient, par exemple `GET /api/shops` avec `id` et `name`.

## 3. Connexion et tokens

### `POST /api/auth/login`

Format inchangé. Requête `{ "email", "password" }`, réponse `data.token`.

**Nouveau : 5 tentatives par minute** pour un même email depuis une même adresse IP. Au-delà, le serveur répond **429** :

```json
{ "message": "Too Many Attempts." }
```

L'en-tête `Retry-After` donne le nombre de secondes à attendre. **Il faut afficher un message à l'utilisateur** : « Trop de tentatives, réessayez dans N secondes ».

### Durée de vie des tokens

- **Un token inutilisé pendant 90 jours est supprimé** par une tâche quotidienne. Chaque requête authentifiée remet le compteur à zéro : un poste qui synchronise régulièrement n'est jamais déconnecté.
- Un poste resté éteint plus de 90 jours recevra **401** à sa prochaine requête :

```json
{ "message": "Unauthenticated." }
```

**Important :** d'après votre document, un 4xx est un échec que l'application n'affiche pas. Dans ce cas, la synchronisation s'arrêterait sans que personne ne le voie. **Sur un 401, l'application doit supprimer le token stocké et redemander la connexion.** C'est aussi le comportement attendu après un `DELETE /api/auth/logout` ou une révocation par un administrateur.

### Génération de token par un administrateur

Depuis l'interface web, un administrateur peut générer le token d'un compte. **Cela révoque tous les autres tokens de ce compte** : les postes qui l'utilisaient recevront 401 et devront se reconnecter. Rien ne change ici, mais c'est un cas de plus où le 401 doit être géré.

## 4. Synchronisation (`POST /api/sync`)

Le format du payload ne change pas, en dehors de la section 1 et de la section 4.5. Le comportement du serveur, lui, change sur quatre points.

### 4.1 Les lignes d'une autre boutique sont ignorées

Avant, un `id` déjà utilisé par une autre boutique écrasait la ligne de cette boutique. Désormais :

- une ligne dont l'`id` appartient à une autre boutique est **ignorée** ;
- une ligne de vente, un paiement ou un mouvement qui pointe vers la vente ou le produit d'une autre boutique est **ignoré** ;
- un `client_id` sur une vente, ou un `sale_id` sur une dépense, qui pointe vers une autre boutique est **vidé**, et la ligne elle-même est enregistrée.

La réponse reste **200** et le reste du payload est enregistré : un refus bloquerait le poste indéfiniment. Les lignes ignorées sont journalisées côté serveur. Avec des `id` générés par le poste (UUID), ce cas ne devrait pas se produire ; s'il se produit, c'est le signe d'un bug ou d'un poste mal configuré, et on vous le signalera.

### 4.2 Téléphone et code-barres ne sont plus uniques côté serveur

Avant, un client avec un téléphone déjà utilisé, même dans une autre boutique, écrasait le client existant au lieu d'être créé. Il en allait de même pour le code-barres des produits.

Désormais, **seul l'`id` compte** pour décider si une ligne est créée ou mise à jour. Le serveur accepte deux clients avec le même téléphone, ou deux produits avec le même code-barres. **Si vous voulez empêcher les doublons dans une boutique, c'est à l'application de le faire**, ce qui est sans doute déjà le cas en local.

`clients[].phone` peut désormais être `null`. Avant, un client sans téléphone faisait échouer la synchronisation.

### 4.3 Codes de réponse

| Code | Corps | Que faire |
|---|---|---|
| 200 | `{ "success": true, "message": "Synchronisation effectuée." }` | Succès |
| 401 | `{ "message": "Unauthenticated." }` | Redemander la connexion (section 3) |
| 403 | `{ "message": "Aucune boutique associée à ce compte." }` | Compte mal configuré : à signaler à l'administrateur |
| 422 | `{ "success": false, "errors": { "expenses.0.amount": ["…"] } }` | Bug de payload : à journaliser côté app avec le détail |
| 500 | `{ "success": false, "message": "La synchronisation a échoué…", "reference": "uuid" }` | Réessayer plus tard |

**Nouveau sur le 500 :** la réponse ne contient plus le message d'erreur technique. Elle contient une `reference`, que nous retrouvons dans les journaux du serveur. **Merci de la journaliser côté app, et de nous la transmettre** quand une synchronisation échoue de façon répétée.

**Limite connue :** sur le 422, les messages sont aujourd'hui des clés brutes (`validation.required`) en français et en arabe. Nous allons ajouter les traductions. Ne vous basez pas sur le texte : utilisez le **nom du champ** (`expenses.0.amount`).

### 4.4 Ordre de déploiement

Aucune contrainte : tous les changements de la section 4 sont compatibles avec les versions actuelles de l'application.

### 4.5 Source des mouvements et stock négatif (réponse à votre document du 2026-10-13)

Tout ce que demandait `docs/backend/2026-10-13-sync-source-mouvements.md` est en place :

- `movements[].source` est validé (`manual`, `sale`, `refund`, `transfer`), stocké et mis à jour à chaque synchronisation.
- Une valeur hors liste, ou `null`, est refusée avec une erreur 422 sur `movements.N.source`.
- Un payload d'une ancienne version, sans ce champ, reste accepté : le mouvement est enregistré en `manual`. Les mouvements déjà en base sont en `manual` jusqu'à la synchronisation suivante de chaque poste.

Deux corrections, trouvées en lisant votre document :

- **Le stock négatif est accepté.** Votre document précise que `products[].quantity` peut être négatif. Le serveur le refusait jusqu'ici avec un 422 sur `products.N.quantity`, ce qui bloquait toute la synchronisation du poste. C'est corrigé. `movements[].quantity` reste positif ou nul, ce qui couvre un ajustement à 0.
- **Un seuil d'alerte absent ou `null` est accepté.** `products[].alert_threshold` absent ou `null` provoquait une erreur 500. Il est désormais enregistré à `0` : l'interface web n'alerte alors que sur un stock nul ou négatif.

Les règles de stock de votre document (un `adjustment` fixe le stock, le stock peut être négatif, seuls les mouvements `manual` changent) sont notées. Elles s'appliqueront si le stock est calculé côté serveur (section 6, point 2). Pour l'instant, `products.quantity` reste la valeur envoyée par le poste.

Ordre de déploiement : libre, comme vous l'aviez noté.

## 5. Interface web

L'interface web d'administration est désormais **réservée aux comptes `admin`**. Un compte caissier qui tente de s'y connecter reçoit « L'interface web est réservée aux administrateurs. »

L'API n'est pas concernée : les caissiers continuent de l'utiliser normalement. Si certains utilisateurs se servaient de l'interface web avec un compte caissier, prévenez-les.

## 6. À cadrer ensemble

L'audit a relevé trois limites du modèle actuel, où chaque synchronisation envoie le contenu complet des tables. Ce sont des changements de protocole, donc à décider ensemble :

1. **Suppressions.** Une ligne supprimée sur le poste n'est jamais supprimée sur le serveur. Proposition : des suppressions logiques (`deleted_at`), synchronisées comme les autres champs.
2. **Stock.** `products.quantity` est écrasé par le dernier poste qui synchronise. Avec deux postes sur une même boutique, l'un écrase le stock de l'autre. Proposition : un stock calculé côté serveur à partir des mouvements, et renvoyé au poste.
3. **Volume.** Chaque synchronisation renvoie tout l'historique de la boutique, et le coût augmente avec le temps. Proposition : n'envoyer que les lignes modifiées depuis la dernière synchronisation réussie, avec un horodatage renvoyé par le serveur.

Questions :

- Combien de postes peuvent travailler en même temps sur une même boutique ?
- Le poste garde-t-il l'historique complet en local, ou en purge-t-il une partie ?
- Comment la boutique de destination d'un transfert est-elle choisie (section 2) ?

## 7. Réponse à votre document du 2026-10-13

Merci pour vos réponses. En résumé : la route des boutiques est en place, et nous proposons un format pour les suppressions logiques, à valider avant de le développer.

### 7.1 `GET /api/shops`

Mêmes conditions d'accès que les transferts : token Sanctum, et compte rattaché à une boutique (sinon 403).

Réponse **200** :

```json
{
  "success": true,
  "message": "OK",
  "data": [
    { "id": "9f1c…", "name": "Boutique Est" },
    { "id": "4a2b…", "name": "Boutique Nord" }
  ]
}
```

Réponses à vos deux questions :

1. **La boutique du compte est exclue** par le serveur. La liste contient donc exactement les destinations acceptées par `POST /api/transfers/store`, sans filtre à faire côté app. Elle est triée par nom.
2. **Oui, vous pouvez la mettre en cache.** Aujourd'hui, une boutique ne peut être ni supprimée ni renommée depuis l'interface web. Un `id` en cache reste donc valable. Si cela change un jour, un `to_shop_id` inconnu est refusé en 422, ce que vous gérez déjà. Nous suggérons de rafraîchir la liste après chaque synchronisation réussie.

Vous pouvez désormais envoyer `to_shop_id` au lieu de `to_shop`. `to_shop` reste accepté pendant la transition.

### 7.2 Suppressions logiques : en place

Nous sommes d'accord avec votre proposition : un champ `deleted_at` sur `products`, `expenses` et `clients`.

| Champ | Type | Obligatoire | Valeur |
|---|---|---|---|
| `deleted_at` | string ISO 8601 (même format que `created_at`) | non | `null` = ligne active |

Réponses à vos trois questions :

1. **Le serveur masque les lignes, il ne les supprime pas.** Côté serveur, supprimer réellement un produit effacerait aussi ses mouvements et ses lignes de vente, et supprimer un client détacherait ses ventes. L'historique serait perdu. Les lignes avec `deleted_at` restent donc en base, mais sont exclues de l'interface web et des rapports.
2. **Pas de restauration prévue**, comme chez vous. Le serveur recopie simplement `deleted_at` à chaque synchronisation : si un jour le poste renvoie `null`, la ligne réapparaît, sans rien à développer de plus.
3. **Lignes supprimées avant ce changement : un nettoyage ponctuel, contrôlé.** Avec un poste par boutique et un payload complet, une ligne présente sur le serveur mais absente du payload a été supprimée sur le poste. Nous n'en ferons **pas** une règle automatique : un poste réinstallé avec une base vide effacerait toute sa boutique. Nous prévoyons plutôt une commande côté serveur, lancée boutique par boutique. Elle liste les lignes absentes de la dernière synchronisation, et un administrateur valide avant qu'elles soient marquées supprimées. Rien à faire côté app.

Transition : un payload sans `deleted_at` (ancienne version) reste accepté et ne modifie pas la valeur en base. Une valeur qui n'est pas une date est refusée en 422 sur `products.N.deleted_at` (de même pour `expenses` et `clients`). Comme le serveur ignore les champs inconnus, l'ordre de déploiement est libre.

**Mise à jour du 2026-10-13 :** vous avez confirmé ce format, il est en place côté serveur, tel que décrit ci-dessus. Précisions :

- Dans l'interface web, les lignes supprimées disparaissent des listes de produits et de dépenses, des compteurs et des alertes de stock. L'historique les garde : les mouvements d'un produit supprimé restent listés, et les ventes et crédits d'un client supprimé gardent son nom. Le reste dû d'un client supprimé reste compté dans les crédits.
- Le nettoyage des lignes effacées avant cette version (réponse 3) se fait boutique par boutique, **après au moins une synchronisation du poste avec la nouvelle version du serveur**. Rien à faire de votre côté : il suffit que vos postes synchronisent normalement.

### 7.3 Stock calculé côté serveur et synchronisation incrémentale

D'accord pour les reporter, puisqu'il n'y a qu'un poste par boutique et que le volume n'est pas un problème. Les règles de stock de votre document du 2026-10-13 sont notées pour le jour où le sujet reviendra.

## Récapitulatif des actions côté app

- [x] Transferts : retirer `shop` et `from_shop`, gérer le 422.
- [ ] Transferts : choisir la destination avec `GET /api/shops` et envoyer `to_shop_id` (section 7.1).
- [x] Connexion : 429 sans objet tant que l'app se connecte par token.
- [x] 401 sur n'importe quelle route : supprimer le token et redemander la connexion.
- [x] Synchronisation : journaliser la `reference` des erreurs 500 et le détail des erreurs 422.
- [x] Répondre aux questions des sections 2 et 6.
- [x] Valider le format de `deleted_at` (section 7.2).
