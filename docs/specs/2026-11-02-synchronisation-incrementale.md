# Synchronisation incrémentale — conception

Date : 2026-11-02. Point 23 de `docs/todo/api.md`. Concerne l'app et le backend (`mepov-backend`).
Les choix faits par Claude sont marqués **(choix Claude)**.

## Pourquoi

Aujourd'hui, toutes les 5 minutes, le poste envoie **toutes** ses tables en une requête (`POST /api/sync`)
et le serveur réécrit chaque ligne. Conséquences constatées en octobre 2026 :

- le coût croît avec l'historique : un poste client ne synchronisait plus (point 22, délai de 60 s
  dépassé) ;
- tout ou rien : une seule ligne invalide (422) bloque toute la synchronisation, indéfiniment ;
- l'app ne sait pas ce que le serveur a déjà accepté, ni ce qui reste à envoyer.

## Objectifs

1. N'envoyer que les lignes créées, modifiées ou supprimées (logiquement) depuis leur dernier envoi
   accepté.
2. Envoyer par lots courts, chacun bien en dessous des délais réseau, quel que soit l'historique.
3. Une ligne refusée ne bloque pas les autres ; elle est signalée.
4. Renvoyer un lot (coupure, timeout) est sans risque : même résultat, pas de doublon.
5. Afficher ce qui reste à envoyer et l'heure de la dernière synchronisation réussie.

## Hors périmètre

- Descente des données serveur → poste (un seul poste par boutique).
- Stock calculé côté serveur à partir des mouvements (idem).
- Transferts : leur file (`TransferWorker`) reste telle quelle.
- Résolution de conflits entre postes : le poste reste la source de vérité de sa boutique.

## Principe

### Suivi des changements (app)

Sur les 7 tables synchronisées (`products`, `clients`, `sales`, `sale_items`, `payments`,
`movements`, `expenses`), deux colonnes entières :

- `sync_rev` : version locale de la ligne, augmentée à chaque création ou modification ;
- `synced_rev` : dernière version acceptée par le serveur.

Une ligne est **à envoyer** si `sync_rev > synced_rev`.

`sync_rev` est tenu par des **triggers SQLite** (`AFTER INSERT`, `AFTER UPDATE OF <colonnes de
données>`) : aucun datasource à modifier, aucun oubli possible ; `UPDATE OF` exclut `sync_rev` et
`synced_rev`, donc pas de déclenchement en boucle. **(choix Claude)**

Compteurs plutôt que dates : indépendants de l'horloge du poste (souvent fausse), et une ligne
modifiée pendant son envoi reste à envoyer (sa version a dépassé celle envoyée). **(choix Claude)**

### Envoi (app)

À chaque passage (worker toutes les 5 minutes, ou bouton « Synchroniser ») :

1. Pour chaque table, dans l'ordre des dépendances : `products`, `clients`, `sales`, `sale_items`,
   `payments`, `movements`, `expenses`.
2. Lire au plus 500 lignes à envoyer (avec leur `sync_rev`), les envoyer en un lot.
3. Pour chaque ligne **acceptée** : `synced_rev = <sync_rev envoyé>` (jamais la valeur courante).
4. Recommencer jusqu'à ce que la table soit vide de lignes à envoyer, ou qu'un lot échoue.
5. Un lot sans réponse (réseau, timeout) arrête le passage ; tout reprend au passage suivant.

Taille de lot : 500 lignes **(choix Claude)**, constante dans le code.

### Réception (backend)

Nouvelle route `POST /api/sync/batch` **(choix Claude)** ; `POST /api/sync` reste en place pour les
postes pas encore mis à jour, puis sera retirée.

- Corps : `{ "table": "<nom>", "rows": [ ... ] }`, mêmes champs et mêmes règles que `/api/sync`
  (`SyncPayloadValidator`, ligne par ligne).
- Lignes valides : upsert par `id` (UUID), comme aujourd'hui, avec les mêmes protections
  (lignes d'une autre boutique ignorées).
- Réponse 200 :
  ```json
  {
    "accepted": ["<id>", "..."],
    "rejected": { "<id>": { "<champ>": ["message"] } }
  }
  ```
- 401, 403, 500 : inchangés (le poste réessaie le lot plus tard).
- Une ligne ignorée car appartenant à une autre boutique est renvoyée dans `rejected` (sinon le poste
  la renverrait indéfiniment).

### Lignes refusées (app)

Une ligne refusée garde `synced_rev < sync_rev`, mais n'est plus renvoyée à chaque passage :
colonne `sync_error` (texte du refus) ; la ligne est exclue des envois tant que `sync_error` est
renseigné et que `sync_rev` n'a pas changé. Une modification de la ligne efface `sync_error`
(trigger) et la remet en file. **(choix Claude)**

Les refus sont journalisés (`network-v2.log`) et comptés à l'écran.

### Mise en service

- Migration : colonnes, triggers, et `sync_rev = 1, synced_rev = 0` sur toutes les lignes
  existantes : le premier passage renvoie tout l'historique, par lots.
- Après une restauration de sauvegarde : tout est remis « à envoyer » (`synced_rev = 0`), sans risque
  puisque l'upsert est idempotent.

### Écran

Près du bouton « Synchroniser » de la barre du haut : nombre de lignes en attente, heure de la
dernière synchronisation réussie (enregistrée localement), et nombre de lignes refusées s'il y en a.
Mise en page laissée au développeur, avec les composants existants (`_TopBarAction`, `AppTexts`).

## Ce qui disparaît

- L'envoi complet des tables (`SyncService._buildPayload`).
- Côté backend, à terme : `POST /api/sync` et la commande `sync:prune-missing` (elle suppose un envoi
  complet ; les suppressions passent par `deleted_at`).

## Tests attendus

- App (SQLite réel) : triggers (création, modification, suppression logique, pas de boucle),
  sélection des lignes à envoyer, lot accepté / partiellement refusé / sans réponse, ligne modifiée
  pendant l'envoi, ordre des tables, mise en service et restauration.
- Backend : lot valide, lot partiellement invalide (acceptées + refusées), ligne d'une autre
  boutique, renvoi du même lot (idempotence), lot de 500 lignes sous quelques secondes.

## Déploiement

1. Backend avec `/api/sync/batch` déployé (l'ancienne route reste).
2. App mise à jour sur les postes.
3. Quand tous les postes sont à jour : retrait de `/api/sync` et de `sync:prune-missing`.

## Laissé au développeur

Découpage des fichiers, nom exact des colonnes et des textes, mise en page du compteur, journalisation.
