# Synchronisation incrémentale — plan d'implémentation

> **Pour les agents :** sous-skill requis : superpowers:subagent-driven-development (recommandé) ou
> superpowers:executing-plans, tâche par tâche. Les étapes utilisent des cases `- [ ]`.

**But :** le poste n'envoie plus que les lignes modifiées, par lots de 500, et le serveur répond ligne
par ligne (acceptées / refusées).

**Architecture :** côté app, des triggers SQLite tiennent un compteur de version par ligne
(`sync_rev`) ; `synced_rev` retient la dernière version acceptée ; un `SyncOutbox` lit les lignes à
envoyer et note les réponses ; `SyncService` envoie table par table. Côté backend, une route
`POST /api/sync/batch` valide ligne par ligne, enregistre les lignes valides et renvoie
`accepted` / `rejected`.

**Stack :** app Flutter (sqflite_common_ffi, Dio, mocktail) ; backend Laravel (Pest, SQLite en test).

**Spec :** `docs/specs/2026-11-02-synchronisation-incrementale.md`

Deux dépôts : backend `D:\Logiciel\laragon\www\mepov-backend` (tâches B1 à B3, à faire **en
premier**), app `D:\Logiciel\Android\AndroidStudioProjects\mepov` (tâches A1 à A4).

## Contraintes globales

- Tables synchronisées, dans cet ordre d'envoi : `products`, `clients`, `sales`, `sale_items`,
  `payments`, `movements`, `expenses`.
- Taille de lot : 500 lignes.
- Route : `POST /api/sync/batch`, corps `{ "table": "<nom>", "rows": [ ... ] }`, réponse 200
  `{ "success": true, "accepted": [ids], "rejected": { "<id>": { "<champ>": ["message"] } } }` ;
  401, 403, 500 inchangés ; 422 seulement pour un corps mal formé (table inconnue, `rows` absent).
- `POST /api/sync` reste en place (postes pas encore mis à jour).
- Compteurs, jamais de dates, pour savoir quoi envoyer.
- App : textes dans `AppTexts`, commentaires et commits en français, jamais de ligne Co-Authored-By.
- Backend : style du code existant (pas de reformatage Pint), messages de commit sans accents,
  `fix(sync):` / `feat(sync):`.

## Points d'attention (non couverts par la spec, testés dans la tâche indiquée)

1. Ligne modifiée pendant l'envoi de son lot : elle doit rester à envoyer (A2).
2. Réponse du serveur incomplète (ids absents) : les lignes sans réponse restent à envoyer, et la
   table s'arrête pour ce passage, sans boucle infinie (A3).
3. Restauration d'une ancienne sauvegarde : tout est renvoyé (A1).
4. `sync:prune-missing` lancé sur une boutique synchronisée par lots : il supprimerait à tort tout ce
   qui n'était pas dans le dernier lot ; il doit refuser (B3).
5. Ligne d'une autre boutique dans un lot : refusée (pas acceptée), sinon le poste la renverrait
   indéfiniment (B2).

---

## Volet backend (`mepov-backend`)

### Tâche B1 : validation d'un lot sans exception

**Fichiers :**
- Modifier : `app/Services/SyncPayloadValidator.php`
- Test : `tests/Unit/SyncPayloadValidatorTest.php` (créer)

**Interfaces :**
- Produit : `SyncPayloadValidator::validateTable(string $table, array $rows): array` qui renvoie
  `['valid' => list<array>, 'rejected' => array<string, array<string, list<string>>>]`. `rejected`
  est indexé par l'`id` de la ligne, ou par `"#<index>"` si l'id manque ou n'est pas une chaîne.
  Table inconnue : `InvalidArgumentException`. Mêmes règles que `rules()` ; seuls les champs connus
  restent dans `valid`.

- [ ] **Étape 1 : écrire les tests** (Pest, `uses(Tests\TestCase::class)` pour les façades)
  - `it keeps valid rows and drops unknown fields` : 2 ventes valides dont une avec `local_only` →
    `valid` a 2 lignes, sans `local_only`, `rejected` vide.
  - `it rejects invalid rows by id` : vente `{id: X, type: 'cheque', ...}` → `rejected[X]` contient
    la clé `type` ; la ligne valide voisine reste dans `valid`.
  - `it keys rows without a usable id by index` : `rows = [['name' => 'x']]` sur `clients` →
    `rejected['#0']` contient `id`.
  - `it refuses an unknown table` : `validateTable('users', [])` lève `InvalidArgumentException`.
- [ ] **Étape 2 :** `php artisan test --compact --filter=SyncPayloadValidatorTest` → échec
  (méthode absente).
- [ ] **Étape 3 :** implémenter `validateTable` en réutilisant `rules()` et la boucle de `validate()`
  (factoriser la validation d'une ligne dans une méthode privée partagée).
- [ ] **Étape 4 :** relancer → succès ; `php artisan test --compact` → toute la suite passe.
- [ ] **Étape 5 :** commit `feat(sync): validation d'un lot ligne par ligne sans exception`.

### Tâche B2 : route `POST /api/sync/batch`

**Fichiers :**
- Modifier : `app/Services/SyncService.php`
- Créer : `app/Http/Controllers/Api/SyncBatchController.php`
- Modifier : `routes/api.php` (dans le groupe `auth:sanctum` + `shop`), `lang/*/sync.php`
  (clé `foreign_row`, ex. « Ligne appartenant à une autre boutique. »)
- Test : `tests/Feature/SyncBatchTest.php` (créer ; fonctions d'aide préfixées `batch…`, les helpers
  Pest sont globaux)

**Interfaces :**
- Consomme : `SyncPayloadValidator::validateTable` (B1).
- Produit : `SyncService::syncBatch(Shop $shop, string $table, array $rows): array` →
  `['accepted' => list<string>, 'ignored' => list<string>]`. Même traitement que `sync()` pour cette
  table seule (valeurs par défaut, `upsertWithDeletedAt`, `upsertInChunks`, lignes d'autres boutiques
  écartées, contraintes désactivées dans une transaction), **sans** toucher `shops.last_synced_at`.
  Factoriser : le traitement d'une table dans `sync()` devient une méthode privée
  `upsertTable(Shop $shop, string $table, array $rows, Carbon $now): void` utilisée par les deux ;
  `withoutOtherShopsRows` rend aussi les ids écartés.

- [ ] **Étape 1 : écrire les tests**
  - `a valid batch is stored and acknowledged` : 3 ventes → 200, `accepted` = leurs 3 ids,
    `rejected` vide, `Sale::count() === 3`.
  - `invalid rows are rejected without blocking the others` : 2 ventes valides + 1 `type: 'cheque'` →
    200, `accepted` 2 ids, `rejected` a l'id fautif avec la clé `type`, `Sale::count() === 2`.
  - `a row of another shop is rejected, not accepted` : vente existante d'une autre boutique renvoyée
    → son id dans `rejected`, pas dans `accepted`, ligne inchangée en base.
  - `resending the same batch changes nothing` : même lot deux fois → 2 × 200, mêmes `accepted`,
    `Sale::count()` inchangé.
  - `a batch does not move last_synced_at` : `shops.last_synced_at` identique avant et après.
  - `a 500 row batch is fast` : 500 lignes de vente (ventes créées avant) → 200 en moins de 5 s.
  - `a malformed body is a 422` : `table: 'users'` → 422 avec erreur sur `table` ; `rows` absent →
    422 avec erreur sur `rows`.
- [ ] **Étape 2 :** `php artisan test --compact --filter=SyncBatchTest` → échec (route absente).
- [ ] **Étape 3 :** implémenter `syncBatch`, le contrôleur (validation du corps, `validateTable`,
  `syncBatch`, réponse ; erreurs 500 avec `reference` comme `SyncController`) et la route.
- [ ] **Étape 4 :** relancer → succès ; suite complète → passe (les tests `/api/sync` existants
  garantissent que `sync()` est inchangé).
- [ ] **Étape 5 :** commit `feat(sync): route POST /api/sync/batch avec accuse de reception par ligne`.

### Tâche B3 : protéger `sync:prune-missing`

**Fichiers :**
- Modifier : `routes/console.php` (commande `sync:prune-missing`)
- Test : `tests/Feature/PruneMissingRowsCommandTest.php`

**Interfaces :** aucune nouvelle. La commande refuse (code de sortie non nul, message explicite) si
une ligne de la boutique, dans l'une des 7 tables, a un `updated_at` postérieur à
`shops.last_synced_at` : signe d'une synchronisation par lots depuis le dernier envoi complet.

- [ ] **Étape 1 :** test `it refuses to prune a shop synced by batches` : sync complète, puis un lot
  `/api/sync/batch` d'une vente → la commande échoue et aucune ligne n'est marquée supprimée.
- [ ] **Étape 2 :** lancer le test → échec.
- [ ] **Étape 3 :** ajouter la garde dans la commande.
- [ ] **Étape 4 :** suite complète → passe.
- [ ] **Étape 5 :** commit `fix(sync): prune-missing refuse une boutique synchronisee par lots`,
  puis `git push master master` (le dépôt distant s'appelle `master`). Ne pas inclure `boost.json`.

---

## Volet app (`mepov`)

### Tâche A1 : migration v18 (suivi des changements)

**Fichiers :**
- Modifier : `lib/cores/services/local_database_service.dart`
- Test : `test/cores/services/local_database_service_test.dart`

**Interfaces :**
- Produit :
  - `static const int currentVersion = 18;`
  - `static const List<String> syncedTables` (ordre des contraintes globales) ;
  - `static Future<void> installSyncTracking(DatabaseExecutor db)` : sur chaque table synchronisée,
    colonnes `sync_rev INTEGER NOT NULL DEFAULT 1`, `synced_rev INTEGER NOT NULL DEFAULT 0`,
    `sync_error TEXT`, et le trigger `<table>_sync_rev` ; crée `sync_state (key TEXT PRIMARY KEY,
    value TEXT)`. Appelée par `_onCreate` (après les tables) et par la migration `oldVersion < 16`.
  - `static Future<void> markAllForResync(DatabaseExecutor db)` : `synced_rev = 0, sync_error = NULL`
    partout.
  - `applyPendingRestore` renvoie `Future<bool>` (vrai si une restauration a été appliquée) ;
    `openAt` appelle `markAllForResync` après ouverture dans ce cas.
- Trigger (algorithme fixé : sans liste de colonnes, pour couvrir les colonnes ajoutées plus tard) :
  ```sql
  CREATE TRIGGER IF NOT EXISTS <table>_sync_rev AFTER UPDATE ON <table>
  WHEN NEW.sync_rev = OLD.sync_rev AND NEW.synced_rev = OLD.synced_rev
   AND NEW.sync_error IS OLD.sync_error
  BEGIN
    UPDATE <table> SET sync_rev = sync_rev + 1, sync_error = NULL WHERE id = NEW.id;
  END
  ```
  Une insertion (y compris `INSERT OR REPLACE`) part avec `sync_rev = 1, synced_rev = 0` : à envoyer.

- [ ] **Étape 1 : écrire les tests** (SQLite réel, `openAt` sur un dossier temporaire)
  - `v18 : une ligne créée est à envoyer` : insertion d'une vente → `sync_rev 1, synced_rev 0`.
  - `v18 : une modification augmente sync_rev et efface sync_error` : `sync_error = 'x'`, puis
    `UPDATE sales SET total = 10` → `sync_rev 2`, `sync_error` null.
  - `v18 : écrire synced_rev ou sync_error ne déclenche rien` : `UPDATE sales SET synced_rev = 1` →
    `sync_rev` reste 1.
  - `v18 : une suppression logique est à envoyer` : `UPDATE products SET deleted_at = …` →
    `sync_rev` augmente.
  - `v18 : migration depuis v17` : base v17 avec une vente existante → après ouverture, colonnes
    présentes, vente à envoyer (`synced_rev 0`), table `sync_state` présente.
  - `restauration : tout est renvoyé` : base avec `synced_rev = sync_rev` partout, fichier
    `restore_pending.db` de même contenu → après `openAt`, `synced_rev = 0` partout.
  - Mettre à jour les assertions de version existantes (17 → 18).
- [ ] **Étape 2 :** `flutter test test/cores/services/local_database_service_test.dart` → échec.
- [ ] **Étape 3 :** implémenter.
- [ ] **Étape 4 :** relancer → succès ; `flutter test` → tout passe (aucun datasource ne doit
  changer de comportement).
- [ ] **Étape 5 :** commit `feat: suivi des lignes à synchroniser (migration v18)`.

### Tâche A2 : `SyncOutbox`

**Fichiers :**
- Créer : `lib/cores/sync/sync_outbox.dart`
- Test : `test/cores/sync/sync_outbox_test.dart`

**Interfaces :**
- Consomme : colonnes et `sync_state` de A1.
- Produit :
  - `class OutboxRow { final String id; final int rev; final Map<String, Object?> data; }` — `data`
    = la ligne sans `sync_rev`, `synced_rev`, `sync_error`.
  - `class SyncBacklog { final int pending; final int rejected; }` (Equatable).
  - `class SyncOutbox { SyncOutbox(Database db); }` avec :
    - `Future<List<OutboxRow>> pending(String table, {int limit = 500})` : `sync_rev > synced_rev
      AND sync_error IS NULL` (+ `id IS NOT NULL` pour `clients`), triées par `rowid` ;
    - `Future<void> markAccepted(String table, Map<String, int> revById)` : `synced_rev = rev` si
      `synced_rev < rev` ;
    - `Future<void> markRejected(String table, Map<String, int> revById, Map<String, String>
      errorById)` : `sync_error = …` seulement si `sync_rev` vaut encore la version envoyée ;
    - `Future<SyncBacklog> backlog()` : totaux sur les 7 tables (`rejected` = `sync_error` non nul
      et `sync_rev > synced_rev`) ;
    - `Future<DateTime?> lastSuccess()` / `Future<void> setLastSuccess(DateTime at)` (clé
      `last_success` de `sync_state`, ISO 8601).

- [ ] **Étape 1 : écrire les tests** (SQLite réel)
  - `pending : lignes à envoyer seulement, sans les colonnes de suivi, limite respectée`.
  - `accepted : la ligne n'est plus à envoyer`.
  - `ligne modifiée pendant l'envoi : reste à envoyer` (lire `pending`, modifier la ligne, puis
    `markAccepted` avec l'ancienne version → toujours dans `pending`).
  - `rejected : exclue de pending, comptée dans backlog ; modifiée ensuite → de nouveau à envoyer`.
  - `rejected après modification : sync_error n'est pas posé` (version différente).
  - `lastSuccess : relu après écriture ; null au départ`.
- [ ] **Étape 2 :** lancer → échec (fichier absent).
- [ ] **Étape 3 :** implémenter.
- [ ] **Étape 4 :** relancer → succès.
- [ ] **Étape 5 :** commit `feat: file des lignes à synchroniser (SyncOutbox)`.

### Tâche A3 : `SyncService` par lots

**Fichiers :**
- Modifier : `lib/cores/sync/sync_service.dart`, `lib/cores/network/api_endpoints.dart`
  (`static const String syncBatch = '/sync/batch';`), `lib/cores/sync/sync_status_service.dart`,
  `lib/cores/sync/sync_worker.dart`, `lib/cores/di/modules/sync_module.dart`
- Test : `test/cores/sync/sync_service_test.dart` (réécrit), `test/cores/sync/sync_worker_test.dart`

**Interfaces :**
- Consomme : `SyncOutbox`, `OutboxRow`, `SyncBacklog` (A2) ; `LocalDatabaseService.syncedTables` (A1).
- Produit :
  - `SyncService({required SyncOutbox outbox, required Dio dio, required NetworkLogService
    networkLog, required SyncStatusService status})` (plus de `db`) ;
  - `Future<SyncResult> replay()` : pour chaque table, lots de `pending(table)` envoyés à
    `ApiEndpoints.syncBatch` ; `markAccepted` / `markRejected` selon la réponse ; arrêt de la table
    si un lot n'a reçu aucune réponse pour aucune de ses lignes. Résultat : `synced` = acceptées,
    `failed` = refusées, `pending` = `backlog().pending` après le passage, `issue` / `unreachable`
    comme aujourd'hui (même traduction 401/403/422/500 et absence de réponse). Passage sans
    problème : `status.clear()` et `setLastSuccess(now)`. Toujours, en fin de passage :
    `refreshStatus()`.
  - `Future<void> refreshStatus()` : met à jour `status.backlog` et `status.lastSuccess`.
  - `SyncStatusService` : `final ValueNotifier<SyncBacklog?> backlog` et
    `final ValueNotifier<DateTime?> lastSuccess`.
  - `SyncWorker.start()` appelle `_syncService.refreshStatus()` (compteur affiché dès le démarrage).
  - Chaque ligne refusée est journalisée : `[Sync] refusée <table> <id> : <champs>`.
- Supprimé : `_buildPayload` et l'appel à `ApiEndpoints.sync`.

- [ ] **Étape 1 : écrire les tests** (Dio simulé avec mocktail comme aujourd'hui, `SyncOutbox`
  réel sur SQLite)
  - `lots : 1 200 ventes partent en 3 lots de 500, 500, 200, toutes acceptées`.
  - `ordre des tables : products avant sales avant sale_items` (ordre des appels capturés).
  - `réponse partielle : les refusées gardent sync_error, les autres sont acceptées ; résultat
    synced/failed exacts`.
  - `réponse incomplète : les lignes sans réponse restent à envoyer, pas de boucle` (le serveur ne
    renvoie que la moitié des ids ; `post` appelé une seule fois pour la table).
  - `sans réponse (réseau) : rien n'est marqué, unreachable = network, lignes toujours en attente`.
  - `401 : SyncUnauthorized signalé, passage interrompu`.
  - `aucun serveur actif : rien n'est envoyé, unreachable = noServer` (conservé).
  - `succès : lastSuccess enregistré, status.backlog à jour, problème précédent effacé`.
  - `rien à envoyer : aucune requête`.
  - Worker : `start rafraîchit le compteur`.
- [ ] **Étape 2 :** lancer → échec.
- [ ] **Étape 3 :** implémenter, brancher `SyncOutbox` dans `sync_module.dart`.
- [ ] **Étape 4 :** `flutter test test/cores/sync test/features/sync` → succès ; `flutter analyze`
  propre ; `flutter test` → tout passe.
- [ ] **Étape 5 :** commit `feat: synchronisation par lots, seulement les lignes modifiées`.

### Tâche A4 : compteur dans la barre du haut

**Fichiers :**
- Modifier : `lib/cores/widgets/app_top_bar.dart`, `lib/cores/helpers/app_texts.dart`
- Test : `test/cores/widgets/app_top_bar_test.dart`

**Interfaces :**
- Consomme : `SyncStatusService.backlog`, `SyncStatusService.lastSuccess` (A3).
- Produit : textes `AppTexts.syncPending(int count)` (« 12 en attente »), `AppTexts.syncRejected(int
  count)` (« 3 refusées »), `AppTexts.syncLastSuccess(String when)` (« Dernière synchronisation :
  … »), `AppTexts.syncNeverSucceeded` (« Jamais synchronisé »). Affichage : à côté du bouton
  « Synchroniser », le nombre en attente (masqué si 0), le nombre de refusées en couleur `danger`
  (masqué si 0) ; info-bulle du bouton = dernière synchronisation (`Convert.dateTimeToDisplay`).

- [ ] **Étape 1 : écrire les tests** (widget, `pumpBar` existant)
  - `compteur : « 12 en attente » affiché, masqué à 0`.
  - `refusées : « 3 refusées » affiché`.
  - `info-bulle : dernière synchronisation, ou « Jamais synchronisé »`.
- [ ] **Étape 2 :** lancer → échec.
- [ ] **Étape 3 :** implémenter (`ValueListenableBuilder` sur les deux notifiers, comme `issue`).
- [ ] **Étape 4 :** `flutter test` → tout passe ; `flutter analyze` propre.
- [ ] **Étape 5 :** cocher le point 23 de `docs/todo/api.md` avec une note, commit
  `feat: lignes en attente et dernière synchronisation dans la barre du haut`.

---

## Déploiement (hors code, à signaler à l'utilisateur)

1. Déployer le backend (B1 à B3) sur le serveur : aucun déploiement automatique.
2. Installer l'app sur les postes. Premier passage : tout l'historique part par lots.
3. Plus tard, quand tous les postes sont à jour : retirer `POST /api/sync` et `sync:prune-missing`.
