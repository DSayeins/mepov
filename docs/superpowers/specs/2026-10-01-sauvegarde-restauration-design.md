# Sauvegarde et restauration de la base locale — Design

**Date :** 2026-10-01
**Issue liée :** #3 (migrations SQLite et perte de données)

## Contexte

Un client utilise la version `108bfbd` : sa base SQLite est en **version 2** dans `Documents\mepov.db`.
La version actuelle ouvre la base dans `getApplicationSupportDirectory()` (version 11). Installée telle quelle,
elle démarrerait sur une base vide : produits, ventes, crédits et dépenses du client deviendraient invisibles.

Plutôt qu'une copie automatique, on ajoute une **fonction générale de sauvegarde et de restauration**, qui sert
aussi à récupérer la base du client.

## Décisions

| Sujet | Décision |
|---|---|
| Portée | Sauvegarde manuelle + sauvegarde automatique + restauration |
| Sauvegarde automatique | À chaque fermeture de l'app, 10 conservées |
| Application de la restauration | Différée au redémarrage, relance automatique de l'app |
| Méthode de copie | `VACUUM INTO` (copie cohérente même pendant une écriture) |
| Migrations v5 (`users`) et v11 (`servers`) | Inchangées : comptes et serveur sont reconfigurés après restauration d'une base v2 |
| Port du serveur | Inchangé (pas de port dans le modèle `Server`) |

## Hors périmètre

- Modification des migrations existantes.
- Sauvegarde distante (serveur, cloud).
- Chiffrement des fichiers de sauvegarde.

## Architecture

### Feature `lib/features/backup/`

```
backup/
  data/
    datasource/backup_local_datasource.dart   ← opérations fichiers + VACUUM INTO, sans try/catch
    repository/backup_repository_impl.dart    ← exceptions → Failure
  domain/
    models/backup_file.dart                   ← chemin, date, taille, origine (manual | auto)
    repository/backup_repository.dart
    usecases/
      create_backup.dart          ← sauvegarde manuelle vers un fichier choisi
      get_auto_backups.dart       ← liste des sauvegardes automatiques
      stage_restore.dart          ← valide le fichier puis le place en restore_pending.db
  presentation/
    bloc/backup_bloc.dart (+ backup_event.dart, backup_state.dart en part of)
    views/backup_screen.dart
```

### Composants transverses (`lib/cores/`)

- **`DatabaseFileValidator`** (`cores/services/`) — ouvre une copie du fichier en lecture seule et vérifie :
  1. que c'est une base SQLite lisible ;
  2. que les tables `products`, `sales`, `sale_items`, `payments` existent ;
  3. que `PRAGMA user_version` est ≤ la version courante de la base (11).
- **`LocalDatabaseService._init`** (modifié) — avant `openDatabase`, si `<AppSupport>\restore_pending.db` existe :
  1. copie la base actuelle (si elle existe) en `<AppSupport>\backups\mepov.pre-restore.<horodatage>.bak` ;
  2. remplace `mepov.db` par `restore_pending.db` ;
  3. supprime `restore_pending.db` ;
  4. ouvre la base : les migrations s'appliquent normalement (ex. v2 → v11).
- **`AppRestarter`** (`cores/services/`) — arrête `SyncWorker` et `TransferWorker`, lance
  `Process.start(Platform.resolvedExecutable, [], mode: ProcessStartMode.detached)` puis `exit(0)`.
- **Sauvegarde automatique** — appelée dans `onExitRequested` (`main.dart`) après l'arrêt des workers.

### Intégration

- **DI :** module `registerBackup(sl, db)` dans `cores/di/modules/backup_module.dart`, appelé par `setupLocator`.
  `BackupBloc` → `registerFactory` ; datasource, repository, use cases, services → `registerLazySingleton`.
- **Route :** `AppRoutes.backup = '/backup'` dans le `ShellRoute`.
- **Sidebar :** entrée « Sauvegarde » dans la section Administration (visible si `isAdmin`).
- **Première configuration :** lien « Restaurer une sauvegarde existante » sous le formulaire de l'étape 1,
  qui utilise le même use case `StageRestore`.
- **Journal d'activité :** `ActivityAction.backupCreated`. Pas d'action pour la restauration : une entrée écrite
  avant le remplacement disparaîtrait avec l'ancienne base. La copie `mepov.pre-restore.<horodatage>.bak` sert de
  trace.
- **Textes :** tous dans `AppTexts`.

## Flux

### Sauvegarde manuelle (admin, écran Sauvegarde)

1. « Sauvegarder maintenant » → `FilePicker.platform.saveFile` propose `mepov_<date>.db`.
2. `CreateBackup` exécute `VACUUM INTO '<chemin>'`.
3. Message de succès avec le chemin ; `ActivityAction.backupCreated` journalisée.
4. Annulation du sélecteur → aucun effet, aucun message.

### Sauvegarde automatique (fermeture)

1. `onExitRequested` : arrêt des workers, puis `VACUUM INTO '<AppSupport>\backups\auto\mepov_<horodatage>.db'`.
2. Suppression des fichiers au-delà des 10 plus récents (tri par horodatage dans le nom).
3. En cas d'échec : `debugPrint`, puis fermeture normale. La fermeture n'est jamais bloquée.

### Restauration

1. Source : fichier choisi via `FilePicker.platform.pickFiles` (extension `.db`), ou sauvegarde automatique
   choisie dans la liste.
2. `StageRestore` → `DatabaseFileValidator`. Invalide → message d'erreur, aucun changement.
3. Dialogue de confirmation : les données actuelles seront remplacées, une copie de sécurité est conservée,
   l'application va redémarrer.
4. Confirmation → copie vers `<AppSupport>\restore_pending.db`, puis `AppRestarter`.
5. Au démarrage : remplacement (voir `LocalDatabaseService._init`), migrations, puis `LaunchScreen`.

**Cas du client (base v2) :** la migration v5 vide `users` et `first_config` ; l'app redirige vers la première
configuration. Le client recrée le compte admin et le serveur, et retrouve ses données métier.

**Point à vérifier en début d'implémentation :** l'enregistrement de la boutique par la première configuration
alors que la table `shops` restaurée contient déjà une ligne (risque de doublon ou de deux boutiques actives).
Le résultat est remonté à l'utilisateur avant de poursuivre.

### Fichiers produits

| Fichier | Emplacement | Suppression |
|---|---|---|
| Sauvegarde manuelle | Choisi par l'utilisateur | Manuelle |
| Sauvegarde automatique | `<AppSupport>\backups\auto\mepov_<horodatage>.db` | Au-delà de 10 |
| Copie avant restauration | `<AppSupport>\backups\mepov.pre-restore.<horodatage>.bak` | Jamais automatique |
| Restauration en attente | `<AppSupport>\restore_pending.db` | Au démarrage suivant |

## Gestion des erreurs

| Situation | Failure | Message `AppTexts` |
|---|---|---|
| Fichier illisible / pas SQLite | `ValidationFailure` | « Ce fichier n'est pas une sauvegarde Mepov valide » |
| Tables clés absentes | `ValidationFailure` | « Ce fichier n'est pas une sauvegarde Mepov valide » |
| `user_version` > 11 | `ValidationFailure` | « Sauvegarde créée par une version plus récente de Mepov » |
| Écriture impossible | `DatabaseFailure` | Message par défaut |
| Annulation du sélecteur | — | Aucun |

**Échec du remplacement au démarrage :** la base actuelle est conservée, `restore_pending.db` est supprimé,
l'app démarre normalement. L'app ne doit jamais rester bloquée au démarrage.

## Interface

### Écran Sauvegarde

- En-tête : boutons « Sauvegarder maintenant » et « Restaurer depuis un fichier ».
- Liste des sauvegardes automatiques : date, taille, action « Restaurer ».
- Dialogue de confirmation avant toute restauration.
- Style aligné sur les écrans Utilisateurs et Logs.

### Première configuration

- Lien « Restaurer une sauvegarde existante » sous le formulaire de l'étape 1. Pas de contrôle de rôle
  (aucun utilisateur n'existe encore).

## Tests

Stack : `bloc_test`, `mocktail`, `sqflite_common_ffi` pour les tests sur base réelle.

- **`DatabaseFileValidator`** : base valide ; fichier non SQLite ; tables manquantes ; version > 11.
- **`BackupLocalDatasource`** : `VACUUM INTO` produit une base lisible au contenu identique ; la rotation conserve
  exactement 10 fichiers, les plus récents.
- **Remplacement au démarrage** : `restore_pending.db` remplace la base ; la copie `.bak` est créée ;
  le fichier en attente est supprimé ; en cas d'échec, la base actuelle est conservée.
- **Migration v2 → v11** : base créée avec le schéma exact de `108bfbd`, remplie de produits, ventes,
  lignes de vente, paiements, clients et dépenses ; après restauration et migration, toutes ces données sont
  présentes.
- **`BackupBloc`** : états Loading / succès / Failure pour la sauvegarde, la liste et la restauration.
