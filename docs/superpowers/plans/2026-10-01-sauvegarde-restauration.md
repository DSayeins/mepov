# Sauvegarde et restauration — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** permettre de sauvegarder la base SQLite (manuellement et automatiquement à la fermeture) et de restaurer une sauvegarde, y compris la base v2 du client installée avec le commit `108bfbd`.

**Architecture :** nouvelle feature `lib/features/backup/` en Clean Architecture (datasource → repository → use cases → BLoC → vues). La restauration est **différée** : le fichier choisi est validé, copié en `restore_pending.db`, puis l'app se relance ; `LocalDatabaseService` remplace la base **avant** de l'ouvrir, et les migrations existantes s'appliquent. Les copies utilisent `VACUUM INTO`.

**Tech Stack :** Flutter desktop Windows, sqflite_common_ffi, flutter_bloc, get_it, dartz, file_picker, intl ; tests avec flutter_test, bloc_test, mocktail.

**Spec :** `docs/superpowers/specs/2026-10-01-sauvegarde-restauration-design.md`

## Global Constraints

- Langue : tout en français (commentaires, messages de commit, textes).
- Aucun texte affiché en dur : tout passe par `AppTexts` (`lib/cores/helpers/app_texts.dart`).
- Datasource : pas de try/catch. Repository : exceptions → `Failure`, retourne `Either<Failure, T>`.
- BLoC : `registerFactory` ; services, datasources, repositories, use cases : `registerLazySingleton`.
- Fichiers `*_event.dart` / `*_state.dart` en `part of` du bloc.
- Version de schéma courante : **11**. Les migrations existantes (`_onUpgrade`) ne sont **pas** modifiées.
- Sauvegardes automatiques : à chaque fermeture, **10** conservées, dans `<AppSupport>\backups\auto\mepov_<yyyyMMdd_HHmmss>.db`.
- Copie avant restauration : `<AppSupport>\backups\mepov.pre-restore.<yyyyMMdd_HHmmss>.bak`, jamais supprimée automatiquement.
- Restauration en attente : `<AppSupport>\restore_pending.db`.
- Tables requises pour qu'un fichier soit restaurable : `products`, `sales`, `sale_items`, `payments`.
- L'app ne doit jamais être bloquée au démarrage ni à la fermeture par une sauvegarde ou une restauration.
- Faits vérifiés sur cette machine : `VACUUM INTO ?` accepte un paramètre lié ; `VACUUM INTO` **échoue si le fichier cible existe** ; ouvrir un fichier non SQLite lève une `DatabaseException` ; `File.rename` remplace la cible existante sous Windows.

## Écarts assumés par rapport à la spec

- `BackupFile` n'a pas de champ « origine » : seules les sauvegardes automatiques sont listées (YAGNI).
- `StageRestore` est découpé en `PrepareRestore` (choix + validation) et `StageRestore` (copie) : la confirmation de l'utilisateur doit s'intercaler entre les deux.
- `AppRestarter` est placé dans `features/backup/data/service/` et non `cores/services/`, car il dépend de `TransferWorker` (feature) : `cores` ne doit pas importer de feature.
- Point « doublon de boutique » de la spec : **vérifié, sans risque**. `FirstSetupLocalDatasource.saveShop` désactive toutes les boutiques puis insère la nouvelle comme active ; l'ancienne reste en base, inactive.

## Review Focus

1. **Journal SQLite orphelin** (`mepov.db-journal` laissé par un plantage) au moment d'une restauration : il serait rejoué sur la base restaurée et la corromprait → il doit être supprimé après le remplacement. Test : Tâche 2.
2. **Fichier de sauvegarde manuelle déjà existant** (l'utilisateur confirme l'écrasement dans la boîte Windows) : `VACUUM INTO` échoue → le fichier doit être supprimé avant. Test : Tâche 4.
3. **Chemin avec espaces et apostrophe** (ex. `D:\Sauvegardes d'Awa\`) : la requête doit utiliser un paramètre lié, pas une concaténation. Test : Tâche 4.
4. **Première installation chez le client** : `restore_pending.db` présent mais aucune `mepov.db` → le remplacement doit fonctionner sans créer de `.bak`. Test : Tâche 2.
5. **Fermeture de l'app sous Windows** : `onExitRequested` doit réellement être appelé (avec `window_manager`) pour que la sauvegarde automatique se fasse. Vérification manuelle : Tâche 7, étape 5.

## Structure des fichiers

| Fichier | Rôle |
|---|---|
| `lib/cores/services/local_database_service.dart` (modifié) | `openAt(dir)`, constantes de noms, `applyPendingRestore(dir)` |
| `lib/cores/error/backup_exception.dart` (créé) | `InvalidBackupException` + `InvalidBackupReason` |
| `lib/cores/services/database_file_validator.dart` (créé) | Vérifie qu'un fichier est une sauvegarde restaurable |
| `lib/features/backup/domain/models/backup_file.dart` | Modèle d'une sauvegarde automatique |
| `lib/features/backup/data/datasource/backup_local_datasource.dart` | `VACUUM INTO`, rotation, liste, mise en attente |
| `lib/features/backup/data/service/backup_picker_service.dart` | Sélecteurs de fichiers (FilePicker) |
| `lib/features/backup/data/service/app_restarter.dart` | Arrêt des workers, fermeture de la base, relance |
| `lib/features/backup/data/repository/backup_repository_impl.dart` | Exceptions → `Failure` |
| `lib/features/backup/domain/repository/backup_repository.dart` | Contrat |
| `lib/features/backup/domain/usecases/*.dart` | `CreateBackup`, `CreateAutoBackup`, `GetAutoBackups`, `PrepareRestore`, `StageRestore` |
| `lib/features/backup/presentation/bloc/backup_bloc.dart` (+ event, state) | Orchestration UI |
| `lib/features/backup/presentation/views/backup_screen.dart` | Écran Sauvegarde |
| `lib/features/backup/presentation/views/backup_restore_listener.dart` | Confirmation, relance, erreurs (partagé) |
| `lib/features/backup/presentation/views/backup_restore_link.dart` | Lien autonome pour la première configuration |
| `lib/cores/di/modules/backup_module.dart` | `registerBackup(sl, db)` |
| `test/helpers/sqlite_test_helper.dart` | Init FFI + dossier temporaire |
| `test/helpers/v2_database_fixture.dart` | Base v2 au schéma exact de `108bfbd` |
| `tool/create_v2_fixture.dart` | Génère une base v2 pour le test manuel |

---

### Tâche 1 : `openAt` et test de migration v2 → v11

**Files:**
- Modify: `lib/cores/services/local_database_service.dart:6-23`
- Create: `test/helpers/sqlite_test_helper.dart`
- Create: `test/helpers/v2_database_fixture.dart`
- Test: `test/cores/services/local_database_service_test.dart`

**Interfaces:**
- Produces :
  - `LocalDatabaseService.currentVersion` (`static const int` = 11)
  - `LocalDatabaseService.fileName` = `'mepov.db'`, `.pendingRestoreFileName` = `'restore_pending.db'`, `.backupsDirName` = `'backups'`
  - `static Future<Database> LocalDatabaseService.openAt(String dirPath)`
  - `void initSqliteFfi()`, `Future<Directory> createTempDir()` (test helper)
  - `Future<void> createV2Database(String path)` (fixture : 1 boutique, 1 produit, 1 vente, 1 ligne, 1 paiement, 1 client, 1 dépense, 1 utilisateur, 1 serveur, `first_config` rempli)

- [ ] **Étape 1 : créer les helpers de test**

`test/helpers/sqlite_test_helper.dart` :

```dart
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Initialise SQLite FFI pour les tests (à appeler dans `setUpAll`).
void initSqliteFfi() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Dossier temporaire propre à un test ; à supprimer dans `tearDown`.
Future<Directory> createTempDir() => Directory.systemTemp.createTemp('mepov_test_');
```

`test/helpers/v2_database_fixture.dart` (schéma copié de `git show 108bfbd:lib/cores/services/local_database_service.dart`) :

```dart
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Crée à [path] une base au schéma exact de la version client (commit 108bfbd, version 2),
/// avec une ligne de données dans chaque table métier.
Future<void> createV2Database(String path) async {
  final db = await databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(version: 2, onCreate: (db, _) => _createV2Schema(db)),
  );
  await _insertSampleData(db);
  await db.close();
}

Future<void> _createV2Schema(Database db) async {
  const statements = [
    '''CREATE TABLE servers (
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, address TEXT NOT NULL,
      port INTEGER NOT NULL, is_active INTEGER NOT NULL DEFAULT 0, email TEXT, password TEXT)''',
    '''CREATE TABLE shops (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, is_active INTEGER NOT NULL DEFAULT 0)''',
    '''CREATE TABLE products (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, price REAL NOT NULL,
      quantity INTEGER NOT NULL DEFAULT 0, alert_threshold INTEGER NOT NULL DEFAULT 0,
      description TEXT, barcode TEXT, created_at TEXT NOT NULL DEFAULT '')''',
    '''CREATE TABLE movements (
      id TEXT PRIMARY KEY, product_id TEXT NOT NULL, type TEXT NOT NULL, quantity INTEGER NOT NULL,
      origin TEXT, destination TEXT, reason TEXT, created_at TEXT NOT NULL)''',
    '''CREATE TABLE sales (
      id TEXT PRIMARY KEY, type TEXT NOT NULL DEFAULT 'sale', status TEXT NOT NULL,
      total INTEGER NOT NULL, payment_method TEXT, client_id TEXT, created_at TEXT NOT NULL)''',
    '''CREATE TABLE sale_items (
      id TEXT PRIMARY KEY, sale_id TEXT NOT NULL, product_id TEXT NOT NULL, product_name TEXT NOT NULL,
      quantity INTEGER NOT NULL, unit_price INTEGER NOT NULL, reduction INTEGER NOT NULL DEFAULT 0)''',
    '''CREATE TABLE clients (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, phone TEXT, created_at TEXT NOT NULL)''',
    '''CREATE TABLE expenses (
      id TEXT PRIMARY KEY, amount INTEGER NOT NULL, description TEXT, category TEXT NOT NULL,
      created_at TEXT NOT NULL)''',
    '''CREATE TABLE payments (
      id TEXT PRIMARY KEY, sale_id TEXT NOT NULL, amount INTEGER NOT NULL,
      payment_method TEXT NOT NULL, created_at TEXT NOT NULL)''',
    '''CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, pin_hash TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'cashier')''',
    '''CREATE TABLE first_config (id INTEGER PRIMARY KEY, configured_at TEXT NOT NULL)''',
    '''CREATE TABLE sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL, created_at TEXT NOT NULL,
      expires_at TEXT NOT NULL)''',
    '''CREATE TABLE expense_categories (id TEXT PRIMARY KEY, name TEXT NOT NULL, created_at TEXT NOT NULL)''',
  ];
  for (final sql in statements) {
    await db.execute(sql);
  }
}

Future<void> _insertSampleData(Database db) async {
  const now = '2026-06-15T10:00:00.000';
  await db.insert('servers', {'name': 'Serveur', 'address': '192.168.1.10', 'port': 8000, 'is_active': 1});
  await db.insert('shops', {'id': 'shop-1', 'name': 'Boutique client', 'is_active': 1});
  await db.insert('products', {'id': 'prod-1', 'name': 'Riz 5 kg', 'price': 4500, 'quantity': 12, 'created_at': now});
  await db.insert('clients', {'id': 'cli-1', 'name': 'Awa', 'phone': '770000000', 'created_at': now});
  await db.insert('sales', {'id': 'sale-1', 'status': 'completed', 'total': 9000, 'client_id': 'cli-1', 'created_at': now});
  await db.insert('sale_items', {
    'id': 'item-1', 'sale_id': 'sale-1', 'product_id': 'prod-1', 'product_name': 'Riz 5 kg',
    'quantity': 2, 'unit_price': 4500,
  });
  await db.insert('payments', {'id': 'pay-1', 'sale_id': 'sale-1', 'amount': 9000, 'payment_method': 'cash', 'created_at': now});
  await db.insert('expenses', {'id': 'exp-1', 'amount': 2000, 'category': 'Transport', 'created_at': now});
  await db.insert('users', {'name': 'Admin', 'pin_hash': r'$2a$10$abcdefghijklmnopqrstuv', 'role': 'admin'});
  await db.insert('first_config', {'id': 1, 'configured_at': now});
}
```

- [ ] **Étape 2 : écrire le test qui échoue**

`test/cores/services/local_database_service_test.dart` :

```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:path/path.dart' as p;

import '../../helpers/sqlite_test_helper.dart';
import '../../helpers/v2_database_fixture.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  setUp(() async => dir = await createTempDir());
  tearDown(() async => dir.delete(recursive: true));

  group('openAt', () {
    test('crée une base neuve à la version courante', () async {
      final db = await LocalDatabaseService.openAt(dir.path);
      expect(await db.getVersion(), LocalDatabaseService.currentVersion);
      expect(File(p.join(dir.path, LocalDatabaseService.fileName)).existsSync(), isTrue);
      await db.close();
    });

    test('une base v2 (version client 108bfbd) conserve ses données métier en v11', () async {
      await createV2Database(p.join(dir.path, LocalDatabaseService.fileName));

      final db = await LocalDatabaseService.openAt(dir.path);

      expect(await db.getVersion(), 11);
      for (final table in ['shops', 'products', 'clients', 'sales', 'sale_items', 'payments', 'expenses']) {
        expect(await db.query(table), hasLength(1), reason: table);
      }
      expect((await db.query('products')).single['name'], 'Riz 5 kg');
      expect((await db.query('expenses')).single['sale_id'], isNull);
      // Migrations v5 et v11 inchangées (décision utilisateur) : comptes et serveur à reconfigurer.
      expect(await db.query('users'), isEmpty);
      expect(await db.query('first_config'), isEmpty);
      expect(await db.query('servers'), isEmpty);
      await db.close();
    });
  });
}
```

- [ ] **Étape 3 : lancer le test pour vérifier qu'il échoue**

Run : `flutter test test/cores/services/local_database_service_test.dart`
Expected : FAIL à la compilation, `openAt` / `currentVersion` / `fileName` n'existent pas.

- [ ] **Étape 4 : implémentation minimale**

Dans `lib/cores/services/local_database_service.dart`, remplacer les lignes 6-23 (début de classe jusqu'à la fin de `_init`) par :

```dart
class LocalDatabaseService {
  LocalDatabaseService._();

  /// Version courante du schéma.
  static const int currentVersion = 11;

  static const String fileName = 'mepov.db';
  static const String pendingRestoreFileName = 'restore_pending.db';
  static const String backupsDirName = 'backups';

  static Database? _db;

  static Future<Database> get db async => _db ??= await _init();

  static Future<Database> _init() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dir = await getApplicationSupportDirectory();

    debugPrint('Database path: ${join(dir.path, fileName)}');

    return openAt(dir.path);
  }

  /// Ouvre la base située dans [dirPath] et applique les migrations.
  static Future<Database> openAt(String dirPath) => openDatabase(
    join(dirPath, fileName),
    version: currentVersion,
    onCreate: _onCreate,
    onUpgrade: _onUpgrade,
  );
```

- [ ] **Étape 5 : lancer le test pour vérifier qu'il passe**

Run : `flutter test test/cores/services/local_database_service_test.dart`
Expected : PASS (2 tests).

- [ ] **Étape 6 : commit**

```bash
git add lib/cores/services/local_database_service.dart test/helpers test/cores/services/local_database_service_test.dart
git commit -m "test: migration v2 → v11 et ouverture de la base par dossier"
```

---

### Tâche 2 : application de la restauration en attente au démarrage

**Files:**
- Modify: `lib/cores/services/local_database_service.dart` (méthode `openAt` + nouvelle méthode `applyPendingRestore`, imports)
- Test: `test/cores/services/local_database_service_test.dart`

**Interfaces:**
- Consumes : `LocalDatabaseService.openAt`, constantes de la Tâche 1, `createV2Database`.
- Produces : `static Future<void> LocalDatabaseService.applyPendingRestore(String dirPath)` — ne lève jamais d'exception.

- [ ] **Étape 1 : écrire les tests qui échouent**

Ajouter dans `main()` de `test/cores/services/local_database_service_test.dart`, après le groupe `openAt` :

```dart
  group('applyPendingRestore', () {
    File current() => File(p.join(dir.path, LocalDatabaseService.fileName));
    File pending() => File(p.join(dir.path, LocalDatabaseService.pendingRestoreFileName));
    List<FileSystemEntity> backups() {
      final d = Directory(p.join(dir.path, LocalDatabaseService.backupsDirName));
      return d.existsSync() ? d.listSync() : [];
    }

    test('ne fait rien sans fichier en attente', () async {
      current().writeAsStringSync('actuelle');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'actuelle');
      expect(backups(), isEmpty);
    });

    test('remplace la base et supprime le fichier en attente', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'restauree');
      expect(pending().existsSync(), isFalse);
    });

    test('garde une copie .bak de la base remplacée', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      final bak = backups().whereType<File>().single;
      expect(p.basename(bak.path), matches(RegExp(r'^mepov\.pre-restore\.\d{8}_\d{6}\.bak$')));
      expect(bak.readAsStringSync(), 'actuelle');
    });

    test('fonctionne sans base existante (première installation)', () async {
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'restauree');
      expect(backups(), isEmpty);
    });

    test('supprime un journal orphelin pour qu\'il ne soit pas rejoué', () async {
      current().writeAsStringSync('actuelle');
      final journal = File('${current().path}-journal')..writeAsStringSync('journal');
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(journal.existsSync(), isFalse);
    });

    test('conserve la base actuelle si le remplacement échoue', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      // Un fichier à la place du dossier backups empêche la copie de sécurité.
      File(p.join(dir.path, LocalDatabaseService.backupsDirName)).writeAsStringSync('bloque');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'actuelle');
      expect(pending().existsSync(), isFalse);
    });

    test('openAt applique la restauration puis migre (scénario client)', () async {
      await LocalDatabaseService.openAt(dir.path).then((db) => db.close());
      await createV2Database(pending().path);

      final db = await LocalDatabaseService.openAt(dir.path);

      expect(await db.getVersion(), 11);
      expect((await db.query('products')).single['name'], 'Riz 5 kg');
      await db.close();
    });
  });
```

- [ ] **Étape 2 : lancer les tests pour vérifier qu'ils échouent**

Run : `flutter test test/cores/services/local_database_service_test.dart`
Expected : FAIL à la compilation, `applyPendingRestore` n'existe pas.

- [ ] **Étape 3 : implémentation**

Ajouter les imports en tête de `lib/cores/services/local_database_service.dart` :

```dart
import 'dart:io';

import 'package:intl/intl.dart';
```

Remplacer `openAt` par :

```dart
  /// Ouvre la base située dans [dirPath] : applique d'abord une éventuelle
  /// restauration en attente, puis les migrations.
  static Future<Database> openAt(String dirPath) async {
    await applyPendingRestore(dirPath);
    return openDatabase(
      join(dirPath, fileName),
      version: currentVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Remplace la base par `restore_pending.db` s'il existe, après en avoir gardé
  /// une copie dans `backups/`. Ne lève jamais d'exception : en cas d'échec,
  /// la base actuelle est conservée et l'app démarre normalement.
  static Future<void> applyPendingRestore(String dirPath) async {
    final pending = File(join(dirPath, pendingRestoreFileName));
    if (!await pending.exists()) return;

    final current = File(join(dirPath, fileName));
    try {
      if (await current.exists()) {
        final backupsDir = await Directory(join(dirPath, backupsDirName)).create(recursive: true);
        final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        await current.copy(join(backupsDir.path, 'mepov.pre-restore.$stamp.bak'));
      }
      await pending.rename(current.path);

      // Un journal laissé par l'ancienne base serait rejoué sur la base restaurée.
      for (final suffix in const ['-journal', '-wal', '-shm']) {
        final leftover = File('${current.path}$suffix');
        if (await leftover.exists()) await leftover.delete();
      }
    } catch (e) {
      debugPrint('[LocalDatabaseService] Restauration annulée : $e');
    } finally {
      if (await pending.exists()) await pending.delete();
    }
  }
```

- [ ] **Étape 4 : lancer les tests pour vérifier qu'ils passent**

Run : `flutter test test/cores/services/local_database_service_test.dart`
Expected : PASS (9 tests).

- [ ] **Étape 5 : commit**

```bash
git add lib/cores/services/local_database_service.dart test/cores/services/local_database_service_test.dart
git commit -m "feat: application de la restauration en attente au démarrage"
```

---

### Tâche 3 : validation d'un fichier de sauvegarde

**Files:**
- Create: `lib/cores/error/backup_exception.dart`
- Create: `lib/cores/services/database_file_validator.dart`
- Test: `test/cores/services/database_file_validator_test.dart`

**Interfaces:**
- Consumes : `LocalDatabaseService.currentVersion`, `LocalDatabaseService.openAt`, `createV2Database`.
- Produces :
  - `enum InvalidBackupReason { notDatabase, missingTables, newerVersion }`
  - `class InvalidBackupException implements Exception { final InvalidBackupReason reason; }`
  - `class DatabaseFileValidator { const DatabaseFileValidator(); Future<void> validate(String path); }` — lève `InvalidBackupException`, ne modifie jamais le fichier source.

- [ ] **Étape 1 : écrire les tests qui échouent**

`test/cores/services/database_file_validator_test.dart` :

```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_helper.dart';
import '../../helpers/v2_database_fixture.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  const validator = DatabaseFileValidator();
  setUp(() async => dir = await createTempDir());
  tearDown(() async => dir.delete(recursive: true));

  Matcher throwsReason(InvalidBackupReason reason) =>
      throwsA(isA<InvalidBackupException>().having((e) => e.reason, 'reason', reason));

  test('accepte une base à la version courante', () async {
    final source = Directory(p.join(dir.path, 'source'))..createSync();
    await LocalDatabaseService.openAt(source.path).then((db) => db.close());
    await expectLater(validator.validate(p.join(source.path, LocalDatabaseService.fileName)), completes);
  });

  test('accepte la base v2 du client', () async {
    final path = p.join(dir.path, 'client.db');
    await createV2Database(path);
    await expectLater(validator.validate(path), completes);
  });

  test('refuse un fichier qui n\'est pas une base SQLite', () async {
    final path = p.join(dir.path, 'notes.db');
    File(path).writeAsStringSync('ceci n\'est pas une base');
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.notDatabase));
  });

  test('refuse un fichier vide', () async {
    final path = p.join(dir.path, 'vide.db');
    File(path).createSync();
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.missingTables));
  });

  test('refuse une base SQLite sans les tables Mepov', () async {
    final path = p.join(dir.path, 'autre.db');
    final db = await databaseFactoryFfi.openDatabase(path);
    await db.execute('CREATE TABLE notes (id INTEGER)');
    await db.close();
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.missingTables));
  });

  test('refuse une base créée par une version plus récente', () async {
    final source = Directory(p.join(dir.path, 'source'))..createSync();
    final db = await LocalDatabaseService.openAt(source.path);
    await db.setVersion(LocalDatabaseService.currentVersion + 1);
    await db.close();
    await expectLater(
      validator.validate(p.join(source.path, LocalDatabaseService.fileName)),
      throwsReason(InvalidBackupReason.newerVersion),
    );
  });

  test('ne crée aucun fichier à côté de la source', () async {
    final source = Directory(p.join(dir.path, 'source'))..createSync();
    final path = p.join(source.path, 'client.db');
    await createV2Database(path);
    await validator.validate(path);
    expect(source.listSync().map((e) => p.basename(e.path)), ['client.db']);
  });
}
```

- [ ] **Étape 2 : lancer les tests pour vérifier qu'ils échouent**

Run : `flutter test test/cores/services/database_file_validator_test.dart`
Expected : FAIL à la compilation (fichiers inexistants).

- [ ] **Étape 3 : implémentation**

`lib/cores/error/backup_exception.dart` :

```dart
/// Raison pour laquelle un fichier ne peut pas être restauré.
enum InvalidBackupReason { notDatabase, missingTables, newerVersion }

/// Levée quand un fichier choisi n'est pas une sauvegarde Mepov restaurable.
class InvalidBackupException implements Exception {
  const InvalidBackupException(this.reason);

  final InvalidBackupReason reason;

  @override
  String toString() => 'InvalidBackupException($reason)';
}
```

`lib/cores/services/database_file_validator.dart` :

```dart
import 'dart:io';

import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Vérifie qu'un fichier est une sauvegarde Mepov restaurable.
/// Travaille sur une copie temporaire : le fichier source n'est jamais modifié.
class DatabaseFileValidator {
  const DatabaseFileValidator();

  static const List<String> requiredTables = ['products', 'sales', 'sale_items', 'payments'];

  /// Lève [InvalidBackupException] si [path] ne peut pas être restauré.
  Future<void> validate(String path) async {
    final tempDir = await Directory.systemTemp.createTemp('mepov_validate_');
    Database? db;
    try {
      final copy = await File(path).copy(join(tempDir.path, 'candidate.db'));

      final List<String> tables;
      final int version;
      try {
        db = await databaseFactoryFfi.openDatabase(
          copy.path,
          options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
        );
        final rows = await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'");
        tables = rows.map((row) => row['name'] as String).toList();
        version = await db.getVersion();
      } on DatabaseException {
        throw const InvalidBackupException(InvalidBackupReason.notDatabase);
      }

      if (!requiredTables.every(tables.contains)) {
        throw const InvalidBackupException(InvalidBackupReason.missingTables);
      }
      if (version > LocalDatabaseService.currentVersion) {
        throw const InvalidBackupException(InvalidBackupReason.newerVersion);
      }
    } finally {
      await db?.close();
      await tempDir.delete(recursive: true);
    }
  }
}
```

- [ ] **Étape 4 : lancer les tests pour vérifier qu'ils passent**

Run : `flutter test test/cores/services/database_file_validator_test.dart`
Expected : PASS (7 tests).

- [ ] **Étape 5 : commit**

```bash
git add lib/cores/error/backup_exception.dart lib/cores/services/database_file_validator.dart test/cores/services/database_file_validator_test.dart
git commit -m "feat: validation des fichiers de sauvegarde"
```

---

### Tâche 4 : datasource de sauvegarde

**Files:**
- Create: `lib/features/backup/domain/models/backup_file.dart`
- Create: `lib/features/backup/data/datasource/backup_local_datasource.dart`
- Test: `test/features/backup/data/backup_local_datasource_test.dart`

**Interfaces:**
- Consumes : `DatabaseFileValidator.validate`, constantes de `LocalDatabaseService`, `LocalDatabaseService.openAt`.
- Produces :
  - `class BackupFile { String path; DateTime createdAt; int sizeBytes; }` (Equatable)
  - `class BackupLocalDatasource(Database db, DatabaseFileValidator validator)` avec :
    - `static const int maxAutoBackups = 10`
    - `Future<void> exportTo(String path)`
    - `Future<String> createAutoBackup()` — retourne le chemin créé
    - `Future<List<BackupFile>> getAutoBackups()` — du plus récent au plus ancien
    - `Future<void> validate(String path)`
    - `Future<void> stageRestore(String path)`

- [ ] **Étape 1 : écrire les tests qui échouent**

`test/features/backup/data/backup_local_datasource_test.dart` :

```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late BackupLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    await db.insert('products', {'id': 'prod-1', 'name': 'Riz', 'price': 4500, 'quantity': 3, 'created_at': ''});
    datasource = BackupLocalDatasource(db, const DatabaseFileValidator());
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<List<Map<String, Object?>>> productsIn(String path) async {
    final copy = await databaseFactoryFfi.openDatabase(path, options: OpenDatabaseOptions(readOnly: true));
    final rows = await copy.query('products');
    await copy.close();
    return rows;
  }

  group('exportTo', () {
    test('produit une base lisible au contenu identique', () async {
      final target = p.join(dir.path, 'manuelle.db');
      await datasource.exportTo(target);
      expect((await productsIn(target)).single['name'], 'Riz');
    });

    test('remplace un fichier existant', () async {
      final target = p.join(dir.path, 'manuelle.db');
      File(target).writeAsStringSync('ancien contenu');
      await datasource.exportTo(target);
      expect((await productsIn(target)).single['name'], 'Riz');
    });

    test('accepte un chemin avec espaces et apostrophe', () async {
      final folder = Directory(p.join(dir.path, "Sauvegardes d'Awa"))..createSync();
      final target = p.join(folder.path, "copie l'été.db");
      await datasource.exportTo(target);
      expect(File(target).existsSync(), isTrue);
    });
  });

  group('sauvegardes automatiques', () {
    Directory autoDir() => Directory(p.join(dir.path, LocalDatabaseService.backupsDirName, 'auto'));

    test('crée le dossier et une sauvegarde lisible', () async {
      final path = await datasource.createAutoBackup();
      expect(p.dirname(path), autoDir().path);
      expect(p.basename(path), matches(RegExp(r'^mepov_\d{8}_\d{6}\.db$')));
      expect((await productsIn(path)).single['name'], 'Riz');
    });

    test('ne garde que les 10 plus récentes et ignore les autres fichiers', () async {
      autoDir().createSync(recursive: true);
      for (var i = 10; i < 22; i++) {
        File(p.join(autoDir().path, 'mepov_20260101_0000$i.db')).writeAsStringSync('ancienne');
      }
      final notes = File(p.join(autoDir().path, 'notes.txt'))..writeAsStringSync('à garder');

      final created = await datasource.createAutoBackup();

      final kept = (await datasource.getAutoBackups()).map((b) => p.basename(b.path)).toList();
      expect(kept, hasLength(BackupLocalDatasource.maxAutoBackups));
      expect(kept.first, p.basename(created));
      expect(kept, isNot(contains('mepov_20260101_000012.db')));
      expect(notes.existsSync(), isTrue);
    });

    test('liste vide si aucune sauvegarde', () async {
      expect(await datasource.getAutoBackups(), isEmpty);
    });
  });

  test('stageRestore copie le fichier en restore_pending.db', () async {
    final source = p.join(dir.path, 'source.db');
    await datasource.exportTo(source);
    await datasource.stageRestore(source);
    final pending = File(p.join(dir.path, LocalDatabaseService.pendingRestoreFileName));
    expect(pending.existsSync(), isTrue);
    expect(File(source).existsSync(), isTrue);
  });
}
```

- [ ] **Étape 2 : lancer les tests pour vérifier qu'ils échouent**

Run : `flutter test test/features/backup/data/backup_local_datasource_test.dart`
Expected : FAIL à la compilation (fichiers inexistants).

- [ ] **Étape 3 : implémentation**

`lib/features/backup/domain/models/backup_file.dart` :

```dart
import 'package:equatable/equatable.dart';

/// Sauvegarde automatique présente sur le disque.
class BackupFile extends Equatable {
  const BackupFile({required this.path, required this.createdAt, required this.sizeBytes});

  final String path;
  final DateTime createdAt;
  final int sizeBytes;

  @override
  List<Object?> get props => [path, createdAt, sizeBytes];
}
```

`lib/features/backup/data/datasource/backup_local_datasource.dart` :

```dart
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class BackupLocalDatasource {
  const BackupLocalDatasource(this._db, this._validator);

  /// Nombre de sauvegardes automatiques conservées.
  static const int maxAutoBackups = 10;

  final Database _db;
  final DatabaseFileValidator _validator;

  String get _dirPath => dirname(_db.path);
  String get _autoDirPath => join(_dirPath, LocalDatabaseService.backupsDirName, 'auto');

  /// Copie cohérente de la base vers [path], même pendant une écriture.
  /// `VACUUM INTO` refuse d'écrire sur un fichier existant : il est supprimé avant.
  Future<void> exportTo(String path) async {
    final target = File(path);
    if (await target.exists()) await target.delete();
    await _db.execute('VACUUM INTO ?', [path]);
  }

  /// Crée une sauvegarde automatique puis ne garde que les [maxAutoBackups] plus récentes.
  Future<String> createAutoBackup() async {
    final dir = await Directory(_autoDirPath).create(recursive: true);
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final path = join(dir.path, 'mepov_$stamp.db');
    await exportTo(path);

    final files = await _autoBackupFiles();
    for (final old in files.skip(maxAutoBackups)) {
      await old.delete();
    }
    return path;
  }

  /// Sauvegardes automatiques, de la plus récente à la plus ancienne.
  Future<List<BackupFile>> getAutoBackups() async {
    final files = await _autoBackupFiles();
    return [
      for (final file in files)
        BackupFile(path: file.path, createdAt: (await file.stat()).modified, sizeBytes: await file.length()),
    ];
  }

  Future<void> validate(String path) => _validator.validate(path);

  /// Place [path] en attente : il remplacera la base au prochain démarrage.
  Future<void> stageRestore(String path) async {
    await File(path).copy(join(_dirPath, LocalDatabaseService.pendingRestoreFileName));
  }

  /// Fichiers `mepov_*.db` du dossier automatique, triés du plus récent au plus ancien
  /// (le nom contient l'horodatage `yyyyMMdd_HHmmss`).
  Future<List<File>> _autoBackupFiles() async {
    final dir = Directory(_autoDirPath);
    if (!await dir.exists()) return [];
    final files = await dir
        .list()
        .where((e) => e is File && basename(e.path).startsWith('mepov_') && e.path.endsWith('.db'))
        .cast<File>()
        .toList();
    files.sort((a, b) => basename(b.path).compareTo(basename(a.path)));
    return files;
  }
}
```

- [ ] **Étape 4 : lancer les tests pour vérifier qu'ils passent**

Run : `flutter test test/features/backup/data/backup_local_datasource_test.dart`
Expected : PASS (7 tests).

- [ ] **Étape 5 : commit**

```bash
git add lib/features/backup test/features/backup/data
git commit -m "feat: datasource de sauvegarde (VACUUM INTO, rotation, mise en attente)"
```

---

### Tâche 5 : repository, sélecteurs de fichiers, use cases et textes

**Files:**
- Modify: `lib/cores/helpers/app_texts.dart` (après `navLogs`, ligne 129 ; nouvelle section avant « MESSAGES DE SUCCÈS »)
- Create: `lib/features/backup/data/service/backup_picker_service.dart`
- Create: `lib/features/backup/domain/repository/backup_repository.dart`
- Create: `lib/features/backup/data/repository/backup_repository_impl.dart`
- Create: `lib/features/backup/domain/usecases/create_backup.dart`, `create_auto_backup.dart`, `get_auto_backups.dart`, `prepare_restore.dart`, `stage_restore.dart`
- Test: `test/features/backup/data/backup_repository_impl_test.dart`

**Interfaces:**
- Consumes : `BackupLocalDatasource` (Tâche 4), `InvalidBackupException` / `InvalidBackupReason` (Tâche 3), `BackupFile`.
- Produces :
  - `BackupPickerService { Future<String?> pickSaveLocation(); Future<String?> pickBackupFile(); }`
  - `abstract class BackupRepository` :
    - `Future<Either<Failure, String?>> createBackup()` — `Right(null)` si annulé
    - `Future<Either<Failure, String>> createAutoBackup()`
    - `Future<Either<Failure, List<BackupFile>>> getAutoBackups()`
    - `Future<Either<Failure, String?>> prepareRestore({String? path})` — `Right(null)` si annulé
    - `Future<Either<Failure, Unit>> stageRestore(String path)`
  - Use cases `CreateBackup`, `CreateAutoBackup`, `GetAutoBackups`, `PrepareRestore`, `StageRestore`, chacun avec `call(...)` de même signature que la méthode du repository.
  - Textes `AppTexts` listés à l'étape 1.

- [ ] **Étape 1 : ajouter les textes**

Dans `lib/cores/helpers/app_texts.dart`, juste après la ligne `static const String navLogs = 'Journal';` :

```dart
  static const String navBackup = 'Sauvegarde';
```

Puis, juste avant le bloc de commentaire « MESSAGES DE SUCCÈS » :

```dart
  // ───────────────────────────────────────────
  //  SAUVEGARDE
  // ───────────────────────────────────────────

  static const String backupTitle                 = 'Sauvegarde';
  static const String backupSubtitle              = 'Sauvegarder et restaurer les données de la boutique';
  static const String backupCreate                = 'Sauvegarder maintenant';
  static const String backupRestoreFromFile       = 'Restaurer depuis un fichier';
  static const String backupRestore               = 'Restaurer';
  static const String backupAutoTitle             = 'Sauvegardes automatiques';
  static const String backupAutoEmpty             = 'Aucune sauvegarde automatique';
  static const String backupAutoEmptySubtitle     = 'Une sauvegarde est créée à chaque fermeture de l\'application';
  static const String backupCreatedPrefix         = 'Sauvegarde enregistrée :';
  static const String backupRestoreConfirmTitle   = 'Restaurer cette sauvegarde ?';
  static const String backupRestoreConfirmMessage =
      'Les données actuelles seront remplacées. Une copie de sécurité est conservée. L\'application va redémarrer.';
  static const String backupInvalidFile           = 'Ce fichier n\'est pas une sauvegarde Mepov valide';
  static const String backupNewerVersion          = 'Sauvegarde créée par une version plus récente de Mepov';
  static const String backupSaveDialogTitle       = 'Enregistrer la sauvegarde';
  static const String backupPickDialogTitle       = 'Choisir une sauvegarde';
  static const String backupSizeKb                = 'Ko';
  static const String backupSizeMb                = 'Mo';
  static const String firstSetupRestoreLink       = 'Restaurer une sauvegarde existante';
```

- [ ] **Étape 2 : écrire les tests qui échouent**

`test/features/backup/data/backup_repository_impl_test.dart` :

```dart
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:mepov/features/backup/data/repository/backup_repository_impl.dart';
import 'package:mepov/features/backup/data/service/backup_picker_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements BackupLocalDatasource {}

class _MockPicker extends Mock implements BackupPickerService {}

void main() {
  late _MockDatasource datasource;
  late _MockPicker picker;
  late BackupRepositoryImpl repository;

  setUp(() {
    datasource = _MockDatasource();
    picker = _MockPicker();
    repository = BackupRepositoryImpl(datasource, picker);
  });

  Failure? failureOf<T>(Either<Failure, T> result) => result.fold((f) => f, (_) => null);

  group('createBackup', () {
    test('retourne null sans rien écrire si l\'utilisateur annule', () async {
      when(() => picker.pickSaveLocation()).thenAnswer((_) async => null);
      expect(await repository.createBackup(), const Right<Failure, String?>(null));
      verifyNever(() => datasource.exportTo(any()));
    });

    test('exporte vers le chemin choisi', () async {
      when(() => picker.pickSaveLocation()).thenAnswer((_) async => r'D:\copie.db');
      when(() => datasource.exportTo(any())).thenAnswer((_) async {});
      expect(await repository.createBackup(), const Right<Failure, String?>(r'D:\copie.db'));
      verify(() => datasource.exportTo(r'D:\copie.db')).called(1);
    });

    test('retourne DatabaseFailure si l\'écriture échoue', () async {
      when(() => picker.pickSaveLocation()).thenAnswer((_) async => r'E:\cle.db');
      when(() => datasource.exportTo(any())).thenThrow(const FileSystemException('disque plein'));
      expect(failureOf(await repository.createBackup()), isA<DatabaseFailure>());
    });
  });

  group('prepareRestore', () {
    test('utilise le chemin fourni sans ouvrir le sélecteur', () async {
      when(() => datasource.validate(any())).thenAnswer((_) async {});
      expect(await repository.prepareRestore(path: r'C:\auto.db'), const Right<Failure, String?>(r'C:\auto.db'));
      verifyNever(() => picker.pickBackupFile());
    });

    test('retourne null si l\'utilisateur annule le sélecteur', () async {
      when(() => picker.pickBackupFile()).thenAnswer((_) async => null);
      expect(await repository.prepareRestore(), const Right<Failure, String?>(null));
      verifyNever(() => datasource.validate(any()));
    });

    test('fichier invalide → ValidationFailure avec le message dédié', () async {
      when(() => picker.pickBackupFile()).thenAnswer((_) async => r'C:\photo.db');
      when(() => datasource.validate(any()))
          .thenThrow(const InvalidBackupException(InvalidBackupReason.notDatabase));
      final failure = failureOf(await repository.prepareRestore());
      expect(failure, isA<ValidationFailure>());
      expect(failure!.message, AppTexts.backupInvalidFile);
    });

    test('tables manquantes → message fichier invalide', () async {
      when(() => datasource.validate(any()))
          .thenThrow(const InvalidBackupException(InvalidBackupReason.missingTables));
      expect(failureOf(await repository.prepareRestore(path: 'x.db'))!.message, AppTexts.backupInvalidFile);
    });

    test('version plus récente → message dédié', () async {
      when(() => datasource.validate(any()))
          .thenThrow(const InvalidBackupException(InvalidBackupReason.newerVersion));
      expect(failureOf(await repository.prepareRestore(path: 'x.db'))!.message, AppTexts.backupNewerVersion);
    });
  });

  test('stageRestore retourne DatabaseFailure si la copie échoue', () async {
    when(() => datasource.stageRestore(any())).thenThrow(const FileSystemException('accès refusé'));
    expect(failureOf(await repository.stageRestore('x.db')), isA<DatabaseFailure>());
  });

  test('getAutoBackups retourne DatabaseFailure en cas d\'erreur', () async {
    when(() => datasource.getAutoBackups()).thenThrow(const FileSystemException('illisible'));
    expect(failureOf(await repository.getAutoBackups()), isA<DatabaseFailure>());
  });
}
```

- [ ] **Étape 3 : lancer les tests pour vérifier qu'ils échouent**

Run : `flutter test test/features/backup/data/backup_repository_impl_test.dart`
Expected : FAIL à la compilation (repository et picker inexistants).

- [ ] **Étape 4 : implémentation**

`lib/features/backup/data/service/backup_picker_service.dart` :

```dart
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:path/path.dart';

/// Sélecteurs de fichiers Windows pour la sauvegarde et la restauration.
class BackupPickerService {
  const BackupPickerService();

  /// Emplacement de la sauvegarde manuelle, ou null si annulé.
  Future<String?> pickSaveLocation() async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: AppTexts.backupSaveDialogTitle,
      fileName: 'mepov_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.db',
      type: FileType.custom,
      allowedExtensions: ['db'],
    );
    if (path == null || extension(path).toLowerCase() == '.db') return path;
    return '$path.db';
  }

  /// Fichier à restaurer, ou null si annulé.
  Future<String?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: AppTexts.backupPickDialogTitle,
      type: FileType.custom,
      allowedExtensions: ['db', 'bak'],
    );
    return result?.files.single.path;
  }
}
```

`lib/features/backup/domain/repository/backup_repository.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';

abstract class BackupRepository {
  /// Demande un emplacement puis sauvegarde. `Right(null)` si l'utilisateur annule.
  Future<Either<Failure, String?>> createBackup();

  /// Sauvegarde automatique avec rotation. Retourne le chemin créé.
  Future<Either<Failure, String>> createAutoBackup();

  Future<Either<Failure, List<BackupFile>>> getAutoBackups();

  /// Valide [path], ou un fichier choisi par l'utilisateur si [path] est null.
  /// Retourne le chemin validé, `Right(null)` si l'utilisateur annule.
  Future<Either<Failure, String?>> prepareRestore({String? path});

  /// Place [path] en attente de restauration au prochain démarrage.
  Future<Either<Failure, Unit>> stageRestore(String path);
}
```

`lib/features/backup/data/repository/backup_repository_impl.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:mepov/features/backup/data/service/backup_picker_service.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._datasource, this._picker);

  final BackupLocalDatasource _datasource;
  final BackupPickerService _picker;

  @override
  Future<Either<Failure, String?>> createBackup() async {
    try {
      final path = await _picker.pickSaveLocation();
      if (path == null) return const Right(null);
      await _datasource.exportTo(path);
      return Right(path);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String>> createAutoBackup() async {
    try {
      return Right(await _datasource.createAutoBackup());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<BackupFile>>> getAutoBackups() async {
    try {
      return Right(await _datasource.getAutoBackups());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String?>> prepareRestore({String? path}) async {
    try {
      final source = path ?? await _picker.pickBackupFile();
      if (source == null) return const Right(null);
      await _datasource.validate(source);
      return Right(source);
    } on InvalidBackupException catch (e) {
      return Left(ValidationFailure(
        message: switch (e.reason) {
          InvalidBackupReason.newerVersion => AppTexts.backupNewerVersion,
          InvalidBackupReason.notDatabase || InvalidBackupReason.missingTables => AppTexts.backupInvalidFile,
        },
      ));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> stageRestore(String path) async {
    try {
      await _datasource.stageRestore(path);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
```

Use cases (un fichier chacun, dans `lib/features/backup/domain/usecases/`) :

`create_backup.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class CreateBackup {
  const CreateBackup(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, String?>> call() => _repository.createBackup();
}
```

`create_auto_backup.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class CreateAutoBackup {
  const CreateAutoBackup(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, String>> call() => _repository.createAutoBackup();
}
```

`get_auto_backups.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class GetAutoBackups {
  const GetAutoBackups(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, List<BackupFile>>> call() => _repository.getAutoBackups();
}
```

`prepare_restore.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class PrepareRestore {
  const PrepareRestore(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, String?>> call({String? path}) => _repository.prepareRestore(path: path);
}
```

`stage_restore.dart` :

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class StageRestore {
  const StageRestore(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, Unit>> call(String path) => _repository.stageRestore(path);
}
```

- [ ] **Étape 5 : lancer les tests pour vérifier qu'ils passent**

Run : `flutter test test/features/backup/data/backup_repository_impl_test.dart`
Expected : PASS (10 tests).

- [ ] **Étape 6 : commit**

```bash
git add lib/cores/helpers/app_texts.dart lib/features/backup test/features/backup/data/backup_repository_impl_test.dart
git commit -m "feat: repository, sélecteurs et use cases de sauvegarde"
```

---

### Tâche 6 : BackupBloc et action de journal

**Files:**
- Modify: `lib/features/log/domain/models/activity_action.dart` (enum + `label`)
- Modify: `lib/features/log/presentation/views/log_screen.dart:204-228` (switchs exhaustifs)
- Create: `lib/features/backup/presentation/bloc/backup_bloc.dart`, `backup_event.dart`, `backup_state.dart`
- Test: `test/features/backup/presentation/backup_bloc_test.dart`

**Interfaces:**
- Consumes : use cases de la Tâche 5, `ActivityLogService.log(ActivityAction, {String? details, String? username})`.
- Produces :
  - `ActivityAction.backupCreated` (label « Sauvegarde créée »)
  - Events : `LoadAutoBackupsRequested()`, `CreateBackupRequested()`, `RestoreRequested({String? path})`, `RestoreConfirmed(String path)`
  - States : `BackupInitial`, `BackupLoading`, `BackupLoaded(List<BackupFile> backups)`, `BackupLoadFailure(String message)`, `BackupProcessing`, `BackupIdle`, `BackupCreated(String path)`, `BackupRestoreReady(String path)`, `BackupRestoreStaged`, `BackupFailure(String message)`

- [ ] **Étape 1 : écrire les tests qui échouent**

`test/features/backup/presentation/backup_bloc_test.dart` :

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/usecases/create_backup.dart';
import 'package:mepov/features/backup/domain/usecases/get_auto_backups.dart';
import 'package:mepov/features/backup/domain/usecases/prepare_restore.dart';
import 'package:mepov/features/backup/domain/usecases/stage_restore.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreateBackup extends Mock implements CreateBackup {}

class _MockGetAutoBackups extends Mock implements GetAutoBackups {}

class _MockPrepareRestore extends Mock implements PrepareRestore {}

class _MockStageRestore extends Mock implements StageRestore {}

class _MockActivityLog extends Mock implements ActivityLogService {}

void main() {
  late _MockCreateBackup createBackup;
  late _MockGetAutoBackups getAutoBackups;
  late _MockPrepareRestore prepareRestore;
  late _MockStageRestore stageRestore;
  late _MockActivityLog activityLog;

  setUpAll(() => registerFallbackValue(ActivityAction.login));

  setUp(() {
    createBackup = _MockCreateBackup();
    getAutoBackups = _MockGetAutoBackups();
    prepareRestore = _MockPrepareRestore();
    stageRestore = _MockStageRestore();
    activityLog = _MockActivityLog();
    when(() => activityLog.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  BackupBloc buildBloc() => BackupBloc(
    createBackup: createBackup,
    getAutoBackups: getAutoBackups,
    prepareRestore: prepareRestore,
    stageRestore: stageRestore,
    activityLogService: activityLog,
  );

  final backup = BackupFile(path: r'C:\auto\mepov_20261001_180000.db', createdAt: DateTime(2026, 10, 1, 18), sizeBytes: 2048);

  blocTest<BackupBloc, BackupState>(
    'charge la liste des sauvegardes automatiques',
    build: buildBloc,
    setUp: () => when(() => getAutoBackups()).thenAnswer((_) async => Right([backup])),
    act: (bloc) => bloc.add(const LoadAutoBackupsRequested()),
    expect: () => [const BackupLoading(), BackupLoaded([backup])],
  );

  blocTest<BackupBloc, BackupState>(
    'échec de chargement → BackupLoadFailure',
    build: buildBloc,
    setUp: () => when(() => getAutoBackups()).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const LoadAutoBackupsRequested()),
    expect: () => [const BackupLoading(), BackupLoadFailure(const DatabaseFailure().message)],
  );

  blocTest<BackupBloc, BackupState>(
    'sauvegarde manuelle réussie → BackupCreated et journalisation',
    build: buildBloc,
    setUp: () => when(() => createBackup()).thenAnswer((_) async => const Right(r'D:\copie.db')),
    act: (bloc) => bloc.add(const CreateBackupRequested()),
    expect: () => [const BackupProcessing(), const BackupCreated(r'D:\copie.db')],
    verify: (_) => verify(() => activityLog.log(ActivityAction.backupCreated, details: r'D:\copie.db')).called(1),
  );

  blocTest<BackupBloc, BackupState>(
    'sauvegarde annulée → BackupIdle sans journalisation',
    build: buildBloc,
    setUp: () => when(() => createBackup()).thenAnswer((_) async => const Right(null)),
    act: (bloc) => bloc.add(const CreateBackupRequested()),
    expect: () => [const BackupProcessing(), const BackupIdle()],
    verify: (_) => verifyNever(() => activityLog.log(any(), details: any(named: 'details'))),
  );

  blocTest<BackupBloc, BackupState>(
    'sauvegarde en échec → BackupFailure',
    build: buildBloc,
    setUp: () => when(() => createBackup()).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const CreateBackupRequested()),
    expect: () => [const BackupProcessing(), BackupFailure(const DatabaseFailure().message)],
  );

  blocTest<BackupBloc, BackupState>(
    'restauration : fichier valide → BackupRestoreReady',
    build: buildBloc,
    setUp: () => when(() => prepareRestore(path: any(named: 'path'))).thenAnswer((_) async => const Right(r'C:\client.db')),
    act: (bloc) => bloc.add(const RestoreRequested()),
    expect: () => [const BackupProcessing(), const BackupRestoreReady(r'C:\client.db')],
  );

  blocTest<BackupBloc, BackupState>(
    'restauration : sélecteur annulé → BackupIdle',
    build: buildBloc,
    setUp: () => when(() => prepareRestore(path: any(named: 'path'))).thenAnswer((_) async => const Right(null)),
    act: (bloc) => bloc.add(const RestoreRequested()),
    expect: () => [const BackupProcessing(), const BackupIdle()],
  );

  blocTest<BackupBloc, BackupState>(
    'restauration : fichier invalide → BackupFailure avec le message du Failure',
    build: buildBloc,
    setUp: () => when(() => prepareRestore(path: any(named: 'path')))
        .thenAnswer((_) async => const Left(ValidationFailure(message: 'invalide'))),
    act: (bloc) => bloc.add(const RestoreRequested(path: r'C:\x.db')),
    expect: () => [const BackupProcessing(), const BackupFailure('invalide')],
    verify: (_) => verify(() => prepareRestore(path: r'C:\x.db')).called(1),
  );

  blocTest<BackupBloc, BackupState>(
    'confirmation → BackupRestoreStaged',
    build: buildBloc,
    setUp: () => when(() => stageRestore(any())).thenAnswer((_) async => const Right(unit)),
    act: (bloc) => bloc.add(const RestoreConfirmed(r'C:\client.db')),
    expect: () => [const BackupProcessing(), const BackupRestoreStaged()],
  );

  blocTest<BackupBloc, BackupState>(
    'confirmation en échec → BackupFailure',
    build: buildBloc,
    setUp: () => when(() => stageRestore(any())).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const RestoreConfirmed(r'C:\client.db')),
    expect: () => [const BackupProcessing(), BackupFailure(const DatabaseFailure().message)],
  );
}
```

- [ ] **Étape 2 : lancer les tests pour vérifier qu'ils échouent**

Run : `flutter test test/features/backup/presentation/backup_bloc_test.dart`
Expected : FAIL à la compilation (bloc inexistant, `ActivityAction.backupCreated` inexistant).

- [ ] **Étape 3 : ajouter l'action de journal**

Dans `lib/features/log/domain/models/activity_action.dart`, remplacer `userDeleted;` par :

```dart
  userDeleted,
  backupCreated;
```

et ajouter dans le switch de `label`, après `userDeleted` :

```dart
    ActivityAction.backupCreated  => 'Sauvegarde créée',
```

Dans `lib/features/log/presentation/views/log_screen.dart`, ajouter dans `_actionIcon` (après la ligne `userDeleted`) :

```dart
    ActivityAction.backupCreated  => Icons.save_alt_rounded,
```

et dans `_actionColor` (après la ligne `userDeleted`) :

```dart
    ActivityAction.backupCreated  => AppColors.success,
```

- [ ] **Étape 4 : implémenter le bloc**

`lib/features/backup/presentation/bloc/backup_event.dart` :

```dart
part of 'backup_bloc.dart';

sealed class BackupEvent extends Equatable {
  const BackupEvent();
  @override
  List<Object?> get props => [];
}

final class LoadAutoBackupsRequested extends BackupEvent {
  const LoadAutoBackupsRequested();
}

final class CreateBackupRequested extends BackupEvent {
  const CreateBackupRequested();
}

/// [path] null : l'utilisateur choisit le fichier dans le sélecteur.
final class RestoreRequested extends BackupEvent {
  const RestoreRequested({this.path});
  final String? path;
  @override
  List<Object?> get props => [path];
}

final class RestoreConfirmed extends BackupEvent {
  const RestoreConfirmed(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}
```

`lib/features/backup/presentation/bloc/backup_state.dart` :

```dart
part of 'backup_bloc.dart';

sealed class BackupState extends Equatable {
  const BackupState();
  @override
  List<Object?> get props => [];
}

final class BackupInitial extends BackupState {
  const BackupInitial();
}

/// Chargement de la liste des sauvegardes automatiques.
final class BackupLoading extends BackupState {
  const BackupLoading();
}

final class BackupLoaded extends BackupState {
  const BackupLoaded(this.backups);
  final List<BackupFile> backups;
  @override
  List<Object?> get props => [backups];
}

final class BackupLoadFailure extends BackupState {
  const BackupLoadFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

/// Sauvegarde ou restauration en cours : les boutons sont désactivés.
final class BackupProcessing extends BackupState {
  const BackupProcessing();
}

/// Action annulée par l'utilisateur.
final class BackupIdle extends BackupState {
  const BackupIdle();
}

final class BackupCreated extends BackupState {
  const BackupCreated(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}

/// Fichier validé, en attente de confirmation.
final class BackupRestoreReady extends BackupState {
  const BackupRestoreReady(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}

/// Fichier placé en attente : l'application doit redémarrer.
final class BackupRestoreStaged extends BackupState {
  const BackupRestoreStaged();
}

final class BackupFailure extends BackupState {
  const BackupFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
```

`lib/features/backup/presentation/bloc/backup_bloc.dart` :

```dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/usecases/create_backup.dart';
import 'package:mepov/features/backup/domain/usecases/get_auto_backups.dart';
import 'package:mepov/features/backup/domain/usecases/prepare_restore.dart';
import 'package:mepov/features/backup/domain/usecases/stage_restore.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'backup_event.dart';
part 'backup_state.dart';

class BackupBloc extends Bloc<BackupEvent, BackupState> {
  BackupBloc({
    required CreateBackup createBackup,
    required GetAutoBackups getAutoBackups,
    required PrepareRestore prepareRestore,
    required StageRestore stageRestore,
    required ActivityLogService activityLogService,
  }) : _createBackup = createBackup,
       _getAutoBackups = getAutoBackups,
       _prepareRestore = prepareRestore,
       _stageRestore = stageRestore,
       _activityLogService = activityLogService,
       super(const BackupInitial()) {
    on<LoadAutoBackupsRequested>(_onLoad);
    on<CreateBackupRequested>(_onCreate);
    on<RestoreRequested>(_onRestoreRequested);
    on<RestoreConfirmed>(_onRestoreConfirmed);
  }

  final CreateBackup _createBackup;
  final GetAutoBackups _getAutoBackups;
  final PrepareRestore _prepareRestore;
  final StageRestore _stageRestore;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadAutoBackupsRequested event, Emitter<BackupState> emit) async {
    emit(const BackupLoading());
    final result = await _getAutoBackups();
    result.fold(
      (failure) => emit(BackupLoadFailure(failure.message)),
      (backups) => emit(BackupLoaded(backups)),
    );
  }

  Future<void> _onCreate(CreateBackupRequested event, Emitter<BackupState> emit) async {
    emit(const BackupProcessing());
    final result = await _createBackup();
    result.fold(
      (failure) => emit(BackupFailure(failure.message)),
      (path) {
        if (path == null) return emit(const BackupIdle());
        _activityLogService.log(ActivityAction.backupCreated, details: path);
        emit(BackupCreated(path));
      },
    );
  }

  Future<void> _onRestoreRequested(RestoreRequested event, Emitter<BackupState> emit) async {
    emit(const BackupProcessing());
    final result = await _prepareRestore(path: event.path);
    result.fold(
      (failure) => emit(BackupFailure(failure.message)),
      (path) => emit(path == null ? const BackupIdle() : BackupRestoreReady(path)),
    );
  }

  Future<void> _onRestoreConfirmed(RestoreConfirmed event, Emitter<BackupState> emit) async {
    emit(const BackupProcessing());
    final result = await _stageRestore(event.path);
    result.fold(
      (failure) => emit(BackupFailure(failure.message)),
      (_) => emit(const BackupRestoreStaged()),
    );
  }
}
```

- [ ] **Étape 5 : lancer les tests pour vérifier qu'ils passent**

Run : `flutter test test/features/backup/presentation/backup_bloc_test.dart`
Expected : PASS (10 tests).

Run : `flutter analyze`
Expected : `No issues found!` (les switchs de `log_screen.dart` sont exhaustifs).

- [ ] **Étape 6 : commit**

```bash
git add lib/features/log lib/features/backup/presentation/bloc test/features/backup/presentation
git commit -m "feat: BackupBloc et action de journal backupCreated"
```

---

### Tâche 7 : relance de l'app, injection de dépendances, sauvegarde à la fermeture

**Files:**
- Create: `lib/features/backup/data/service/app_restarter.dart`
- Create: `lib/cores/di/modules/backup_module.dart`
- Modify: `lib/cores/di/service_locator.dart` (import + appel `registerBackup(sl, db);` après `registerPromotion(sl, db);`)
- Modify: `lib/main.dart:89-98` (`onExitRequested`)

**Interfaces:**
- Consumes : `SyncWorker.dispose()`, `TransferWorker.dispose()`, tout ce qui précède.
- Produces : `AppRestarter.restart()` (`Future<void>`, ne revient pas : `exit(0)`), `registerBackup(GetIt sl, Database db)`.

Pas de test automatique : `restart` termine le processus. Vérification manuelle aux étapes 4 et 5.

- [ ] **Étape 1 : créer `AppRestarter`**

`lib/features/backup/data/service/app_restarter.dart` :

```dart
import 'dart:io';

import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Relance l'application pour appliquer une restauration en attente.
class AppRestarter {
  const AppRestarter({
    required Database db,
    required SyncWorker syncWorker,
    required TransferWorker transferWorker,
  }) : _db = db,
       _syncWorker = syncWorker,
       _transferWorker = transferWorker;

  final Database _db;
  final SyncWorker _syncWorker;
  final TransferWorker _transferWorker;

  /// Arrête les workers et ferme la base (sinon Windows verrouille `mepov.db`
  /// et le remplacement échoue au démarrage), lance une nouvelle instance puis quitte.
  Future<void> restart() async {
    _syncWorker.dispose();
    _transferWorker.dispose();
    await _db.close();
    await Process.start(Platform.resolvedExecutable, const [], mode: ProcessStartMode.detached);
    exit(0);
  }
}
```

- [ ] **Étape 2 : créer le module DI et l'enregistrer**

`lib/cores/di/modules/backup_module.dart` :

```dart
import 'package:get_it/get_it.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:mepov/features/backup/data/repository/backup_repository_impl.dart';
import 'package:mepov/features/backup/data/service/app_restarter.dart';
import 'package:mepov/features/backup/data/service/backup_picker_service.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';
import 'package:mepov/features/backup/domain/usecases/create_auto_backup.dart';
import 'package:mepov/features/backup/domain/usecases/create_backup.dart';
import 'package:mepov/features/backup/domain/usecases/get_auto_backups.dart';
import 'package:mepov/features/backup/domain/usecases/prepare_restore.dart';
import 'package:mepov/features/backup/domain/usecases/stage_restore.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerBackup(GetIt sl, Database db) {
  sl.registerLazySingleton<DatabaseFileValidator>(() => const DatabaseFileValidator());
  sl.registerLazySingleton<BackupPickerService>(() => const BackupPickerService());
  sl.registerLazySingleton<BackupLocalDatasource>(() => BackupLocalDatasource(db, sl()));
  sl.registerLazySingleton<BackupRepository>(() => BackupRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => CreateBackup(sl()));
  sl.registerLazySingleton(() => CreateAutoBackup(sl()));
  sl.registerLazySingleton(() => GetAutoBackups(sl()));
  sl.registerLazySingleton(() => PrepareRestore(sl()));
  sl.registerLazySingleton(() => StageRestore(sl()));
  sl.registerLazySingleton(() => AppRestarter(db: db, syncWorker: sl(), transferWorker: sl()));
  sl.registerFactory(
    () => BackupBloc(
      createBackup: sl(),
      getAutoBackups: sl(),
      prepareRestore: sl(),
      stageRestore: sl(),
      activityLogService: sl(),
    ),
  );
}
```

Dans `lib/cores/di/service_locator.dart`, ajouter l'import :

```dart
import 'package:mepov/cores/di/modules/backup_module.dart';
```

et l'appel juste après `registerPromotion(sl, db);` :

```dart
  registerBackup(sl, db);
```

- [ ] **Étape 3 : sauvegarde automatique à la fermeture**

Dans `lib/main.dart`, ajouter l'import :

```dart
import 'package:mepov/features/backup/domain/usecases/create_auto_backup.dart';
```

et remplacer le callback `onExitRequested` par :

```dart
      onExitRequested: () async {
        // Arrêt propre du worker avant fermeture de la fenêtre.
        sl<SyncWorker>().dispose();
        sl<TransferWorker>().dispose();
        // Sauvegarde automatique : un échec ne doit jamais bloquer la fermeture.
        final result = await sl<CreateAutoBackup>()();
        result.fold((failure) => debugPrint('[Backup] Sauvegarde automatique échouée : ${failure.message}'), (_) {});
        return AppExitResponse.exit;
      },
```

- [ ] **Étape 4 : vérifier analyse et tests**

Run : `flutter analyze`
Expected : `No issues found!`

Run : `flutter test`
Expected : tous les tests passent.

- [ ] **Étape 5 : vérification manuelle de la sauvegarde à la fermeture**

Run : `flutter run -d windows`, se connecter, fermer la fenêtre avec la croix.
Expected : un fichier `mepov_<horodatage>.db` dans `%APPDATA%\<société>\mepov\backups\auto\` (dossier affiché par la ligne `Database path:` de la console).
**Si aucun fichier n'est créé** (`onExitRequested` non appelé à cause de `window_manager`) : s'arrêter et le signaler à l'utilisateur, ne pas improviser de contournement.

- [ ] **Étape 6 : commit**

```bash
git add lib/features/backup/data/service/app_restarter.dart lib/cores/di lib/main.dart
git commit -m "feat: relance de l'app, DI sauvegarde et sauvegarde automatique à la fermeture"
```

---

### Tâche 8 : écran Sauvegarde

**Files:**
- Create: `lib/features/backup/presentation/views/backup_restore_listener.dart`
- Create: `lib/features/backup/presentation/views/backup_screen.dart`
- Modify: `lib/cores/router/app_routes.dart` (après `promotions`)
- Modify: `lib/cores/router/app_router.dart` (import + route dans le `ShellRoute`, après `promotions`)
- Modify: `lib/cores/widgets/app_sidebar.dart:43-46` (section Admin)

**Interfaces:**
- Consumes : `BackupBloc` et ses états/événements (Tâche 6), `AppRestarter.restart()` (Tâche 7), `showConfirmDialog` (`lib/cores/widgets/app_confirm_dialog.dart`), `context.showSnackBar` (`lib/cores/widgets/app_snack_bar.dart`).
- Produces : `BackupRestoreListener({required Widget child})` — à placer sous un `BlocProvider<BackupBloc>` ; `BackupScreen` ; `AppRoutes.backup = '/backup'`.

- [ ] **Étape 1 : listener partagé**

`lib/features/backup/presentation/views/backup_restore_listener.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/backup/data/service/app_restarter.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';

/// Fin du parcours de restauration : confirmation, relance de l'app, erreurs.
/// À placer sous un `BlocProvider<BackupBloc>`.
class BackupRestoreListener extends StatelessWidget {
  const BackupRestoreListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<BackupBloc, BackupState>(
      listenWhen: (_, s) => s is BackupRestoreReady || s is BackupRestoreStaged || s is BackupFailure,
      listener: (context, state) {
        switch (state) {
          case BackupRestoreReady(:final path):
            showConfirmDialog(
              context: context,
              title: AppTexts.backupRestoreConfirmTitle,
              message: AppTexts.backupRestoreConfirmMessage,
              confirmLabel: AppTexts.backupRestore,
              isDanger: true,
              onConfirm: () => context.read<BackupBloc>().add(RestoreConfirmed(path)),
            );
          case BackupRestoreStaged():
            sl<AppRestarter>().restart();
          case BackupFailure(:final message):
            context.showSnackBar(message, type: SnackBarType.error);
          default:
            break;
        }
      },
      child: child,
    );
  }
}
```

- [ ] **Étape 2 : écran**

`lib/features/backup/presentation/views/backup_screen.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/backup/presentation/views/backup_restore_listener.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BackupBloc>()..add(const LoadAutoBackupsRequested()),
      child: const BackupRestoreListener(child: _BackupView()),
    );
  }
}

class _BackupView extends StatelessWidget {
  const _BackupView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<BackupBloc, BackupState>(
      listenWhen: (_, s) => s is BackupCreated,
      listener: (context, state) => context.showSnackBar(
        '${AppTexts.backupCreatedPrefix} ${(state as BackupCreated).path}',
        type: SnackBarType.success,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(),
            const SizedBox(height: AppSpacing.xl),
            Text(AppTexts.backupAutoTitle, style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.md),
            const Expanded(child: _AutoBackupList()),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppTexts.backupTitle, style: AppTextStyles.h2),
              const SizedBox(height: 2),
              Text(AppTexts.backupSubtitle, style: AppTextStyles.bodySm),
            ],
          ),
        ),
        BlocBuilder<BackupBloc, BackupState>(
          builder: (context, state) {
            final busy = state is BackupProcessing;
            final bloc = context.read<BackupBloc>();
            return Row(
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : () => bloc.add(const RestoreRequested()),
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text(AppTexts.backupRestoreFromFile),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: busy ? null : () => bloc.add(const CreateBackupRequested()),
                  icon: const Icon(Icons.save_alt_rounded, size: 18),
                  label: const Text(AppTexts.backupCreate),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AutoBackupList extends StatelessWidget {
  const _AutoBackupList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BackupBloc, BackupState>(
      buildWhen: (_, s) => s is BackupLoading || s is BackupLoaded || s is BackupLoadFailure,
      builder: (context, state) {
        if (state is BackupLoadFailure) {
          return Center(child: Text(state.message, style: AppTextStyles.body));
        }
        if (state is! BackupLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.backups.isEmpty) return const _EmptyList();
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ListView.separated(
              itemCount: state.backups.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
              itemBuilder: (_, index) => _BackupRow(backup: state.backups[index]),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.backup_outlined, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: AppSpacing.md),
          Text(AppTexts.backupAutoEmpty, style: AppTextStyles.body),
          const SizedBox(height: 4),
          Text(AppTexts.backupAutoEmptySubtitle, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _BackupRow extends StatelessWidget {
  const _BackupRow({required this.backup});

  final BackupFile backup;

  String get _size {
    final kb = backup.sizeBytes / 1024;
    return kb < 1024
        ? '${kb.toStringAsFixed(0)} ${AppTexts.backupSizeKb}'
        : '${(kb / 1024).toStringAsFixed(1)} ${AppTexts.backupSizeMb}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(backup.createdAt),
              style: AppTextStyles.body,
            ),
          ),
          Text(_size, style: AppTextStyles.caption),
          const SizedBox(width: AppSpacing.lg),
          TextButton(
            onPressed: () => context.read<BackupBloc>().add(RestoreRequested(path: backup.path)),
            child: const Text(AppTexts.backupRestore),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Étape 3 : route et barre latérale**

`lib/cores/router/app_routes.dart`, après `static const promotions = '/promotions';` :

```dart
  static const backup = '/backup';
```

`lib/cores/router/app_router.dart` : ajouter l'import

```dart
import 'package:mepov/features/backup/presentation/views/backup_screen.dart';
```

et, dans le `ShellRoute`, après la route `AppRoutes.promotions` :

```dart
        GoRoute(path: AppRoutes.backup, builder: (_, _) => const BackupScreen()),
```

`lib/cores/widgets/app_sidebar.dart`, dans la section Admin, après la ligne `_NavItem(Icons.history_rounded, AppTexts.navLogs, AppRoutes.logs),` :

```dart
                        _NavItem(Icons.backup_outlined, AppTexts.navBackup, AppRoutes.backup),
```

- [ ] **Étape 4 : vérifier**

Run : `flutter analyze`
Expected : `No issues found!`

Run : `flutter run -d windows`, se connecter en admin, ouvrir « Sauvegarde ».
Expected :
- la liste montre la sauvegarde automatique créée à la Tâche 7 ;
- « Sauvegarder maintenant » → boîte Windows → message vert avec le chemin ; le fichier existe ; une ligne « Sauvegarde créée » apparaît dans Journal ;
- « Restaurer depuis un fichier » sur un fichier `.txt` renommé en `.db` → message rouge « Ce fichier n'est pas une sauvegarde Mepov valide » ;
- un utilisateur caissier ne voit pas l'entrée « Sauvegarde ».

- [ ] **Étape 5 : commit**

```bash
git add lib/features/backup/presentation/views lib/cores/router lib/cores/widgets/app_sidebar.dart
git commit -m "feat: écran Sauvegarde"
```

---

### Tâche 9 : lien de restauration sur la première configuration

**Files:**
- Create: `lib/features/backup/presentation/views/backup_restore_link.dart`
- Modify: `lib/features/first_setup/presentation/views/first_setup_screen.dart` (import)
- Modify: `lib/features/first_setup/presentation/views/first_setup_user_form.dart` (sous le bouton)

**Interfaces:**
- Consumes : `BackupBloc`, `RestoreRequested`, `BackupRestoreListener`.
- Produces : `BackupRestoreLink` (widget autonome, fournit son propre `BackupBloc`).

- [ ] **Étape 1 : créer le lien**

`lib/features/backup/presentation/views/backup_restore_link.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/backup/presentation/views/backup_restore_listener.dart';

/// Lien « Restaurer une sauvegarde existante », utilisable hors de l'écran Sauvegarde.
class BackupRestoreLink extends StatelessWidget {
  const BackupRestoreLink({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BackupBloc>(),
      child: BackupRestoreListener(
        child: BlocBuilder<BackupBloc, BackupState>(
          builder: (context, state) => Center(
            child: TextButton.icon(
              onPressed: state is BackupProcessing
                  ? null
                  : () => context.read<BackupBloc>().add(const RestoreRequested()),
              icon: const Icon(Icons.restore_rounded, size: 16),
              label: const Text(AppTexts.firstSetupRestoreLink),
            ),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Étape 2 : l'intégrer**

Dans `lib/features/first_setup/presentation/views/first_setup_screen.dart`, ajouter l'import (les fichiers `part` en héritent) :

```dart
import 'package:mepov/features/backup/presentation/views/backup_restore_link.dart';
```

Dans `lib/features/first_setup/presentation/views/first_setup_user_form.dart`, juste après le `BlocBuilder<FirstSetupBloc, FirstSetupState>` du bouton (dernier enfant de la `Column` du formulaire) :

```dart
                const SizedBox(height: AppSpacing.md),
                const BackupRestoreLink(),
```

- [ ] **Étape 3 : vérifier**

Run : `flutter analyze`
Expected : `No issues found!`

- [ ] **Étape 4 : commit**

```bash
git add lib/features/backup/presentation/views/backup_restore_link.dart lib/features/first_setup/presentation/views
git commit -m "feat: restauration depuis la première configuration"
```

---

### Tâche 10 : scénario client de bout en bout

**Files:**
- Create: `tool/create_v2_fixture.dart`

**Interfaces:**
- Consumes : `createV2Database` (`test/helpers/v2_database_fixture.dart`).

- [ ] **Étape 1 : script de génération d'une base v2**

`tool/create_v2_fixture.dart` :

```dart
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../test/helpers/v2_database_fixture.dart';

/// Génère une base au format de la version client (108bfbd, v2).
/// Usage : dart run tool/create_v2_fixture.dart <chemin.db>
Future<void> main(List<String> args) async {
  if (args.length != 1) {
    throw ArgumentError('Usage : dart run tool/create_v2_fixture.dart <chemin.db>');
  }
  sqfliteFfiInit();
  await createV2Database(args.single);
}
```

Run : `dart run tool/create_v2_fixture.dart %TEMP%\client_v2.db`
Expected : le fichier existe.

- [ ] **Étape 2 : simuler la première installation chez le client**

1. Fermer l'app. Renommer le dossier de données (`%APPDATA%\<société>\mepov`, chemin affiché par `Database path:`) en `mepov.sauve` pour repartir de zéro.
2. Run : `flutter run -d windows` → l'app affiche la première configuration.
3. Cliquer « Restaurer une sauvegarde existante », choisir `%TEMP%\client_v2.db`, confirmer.

Expected :
- l'app se relance seule ;
- elle affiche de nouveau la première configuration (migration v5 : comptes vidés, comportement attendu) ;
- après avoir créé l'admin, le serveur et la boutique : le produit « Riz 5 kg », la vente de 9 000 et la dépense « Transport » sont présents ;
- `mepov.db` est à la place de `restore_pending.db`, qui n'existe plus.

- [ ] **Étape 3 : restaurer par-dessus une base existante**

Dans l'écran Sauvegarde, restaurer une sauvegarde automatique.
Expected : relance ; un fichier `backups\mepov.pre-restore.<horodatage>.bak` existe.

- [ ] **Étape 4 : remettre l'environnement de développement**

Fermer l'app, supprimer le dossier `mepov` créé pour le test, renommer `mepov.sauve` en `mepov`.

- [ ] **Étape 5 : vérification finale et commit**

Run : `flutter analyze` → `No issues found!`
Run : `flutter test` → tous les tests passent.

```bash
git add tool/create_v2_fixture.dart
git commit -m "chore: script de génération d'une base v2 pour le test manuel"
```
