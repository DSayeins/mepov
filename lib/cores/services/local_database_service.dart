import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LocalDatabaseService {
  LocalDatabaseService._();

  /// Version courante du schéma.
  static const int currentVersion = 20;

  /// Clé de `app_settings` : instant de mise en service de la clôture de caisse.
  static const String closureServiceStartKey = 'closure_service_start';

  /// Tables à suppression logique (`deleted_at`), voir docs/backend/2026-10-13-confirmation-deleted-at.md.
  static const List<String> softDeletedTables = ['products', 'expenses', 'clients'];

  static const String fileName = 'mepov.db';
  static const String pendingRestoreFileName = 'restore_pending.db';
  static const String backupsDirName = 'backups';

  static Database? _db;

  static bool _restoreFailed = false;

  /// Indique si la dernière restauration en attente a échoué, puis réinitialise l'indicateur.
  static bool consumeRestoreFailure() {
    final failed = _restoreFailed;
    _restoreFailed = false;
    return failed;
  }

  static bool _restoreApplied = false;

  /// Indique si une restauration en attente vient d'être appliquée, puis réinitialise l'indicateur.
  /// Sert à la journaliser dans la base restaurée : une entrée écrite avant le redémarrage serait perdue.
  static bool consumeRestoreApplied() {
    final applied = _restoreApplied;
    _restoreApplied = false;
    return applied;
  }

  static Future<Database> get db async => _db ??= await _init();

  static Future<Database> _init() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dir = await getApplicationSupportDirectory();

    debugPrint('Database path: ${join(dir.path, fileName)}');

    return openAt(dir.path);
  }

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
      _restoreApplied = true;
    } catch (e) {
      _restoreFailed = true;
      debugPrint('[LocalDatabaseService] Restauration annulée : $e');
    } finally {
      try {
        if (await pending.exists()) await pending.delete();
      } catch (e) {
        debugPrint('[LocalDatabaseService] Fichier en attente non supprimé : $e');
      }
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    await _createServersTable(db);
    await _createShopsTable(db);
    await _createProductsTable(db);
    await _createMovementsTable(db);
    await _createSalesTable(db);
    await _createSaleItemsTable(db);
    await _createClientsTable(db);
    await _createExpensesTable(db);
    await _createPaymentsTable(db);
    await _createUsersTable(db);
    await _createFirstConfigTable(db);
    await _createSessionsTable(db);
    await _createExpenseCategoriesTable(db);
    await _createTransfersTable(db);
    await _createTransferQueueTable(db);
    await _createTransfersSentTable(db);
    await _createTransfersReceivedTable(db);
    await _createActivityLogsTable(db);
    await _createShopDestinationsTable(db);
    await _createPromotionsTable(db);
    await _createPromotionProductsTable(db);
    await _createCartTables(db);
    await _createClosureTables(db);
    await _saveClosureServiceStart(db);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createExpenseCategoriesTable(db);
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE expenses ADD COLUMN sale_id TEXT');
    }
    if (oldVersion < 4) {
      await _createTransfersTable(db);
      await _createTransferQueueTable(db);
    }
    if (oldVersion < 5) {
      await db.execute('DROP TABLE IF EXISTS users');
      await db.execute('DROP TABLE IF EXISTS sessions');
      await db.execute('DELETE FROM first_config');
      await _createUsersTable(db);
      await _createSessionsTable(db);
    }
    if (oldVersion < 6) {
      await _createActivityLogsTable(db);
    }
    if (oldVersion < 7) {
      await _createRecipientsTable(db);
    }
    if (oldVersion < 8) {
      await _createTransfersSentTable(db);
      await _createTransfersReceivedTable(db);
    }
    if (oldVersion < 9) {
      await _createPromotionsTable(db);
      await _createPromotionProductsTable(db);
    }
    if (oldVersion < 10) {
      await db.execute('DROP TABLE IF EXISTS promotions');
      await db.execute('DROP TABLE IF EXISTS promotion_products');
      await _createPromotionsTable(db);
      await _createPromotionProductsTable(db);
    }
    if (oldVersion < 11) {
      await db.execute('DROP TABLE IF EXISTS servers');
      await _createServersTable(db);
    }
    if (oldVersion < 12) {
      // Les dépenses existantes sont réputées payées en espèces.
      await db.execute("ALTER TABLE expenses ADD COLUMN payment_method TEXT NOT NULL DEFAULT 'cash'");
    }
    if (oldVersion < 13) {
      await db.execute("ALTER TABLE movements ADD COLUMN source TEXT NOT NULL DEFAULT 'manual'");
      await backfillMovementSource(db);
    }
    if (oldVersion < 14) {
      // Suppressions logiques : la ligne reste (et part dans la synchronisation), masquée de l'interface.
      for (final table in softDeletedTables) {
        await db.execute('ALTER TABLE $table ADD COLUMN deleted_at TEXT');
      }
    }
    if (oldVersion < 15) {
      // Destinations des transferts : liste du serveur (GET /api/shops) au lieu des noms saisis à la main.
      await db.execute('DROP TABLE IF EXISTS recipients');
      await _createShopDestinationsTable(db);
    }
    if (oldVersion < 16) {
      // Auteur de la vente ; inconnu (null) pour les ventes existantes.
      await db.execute('ALTER TABLE sales ADD COLUMN user_id TEXT');
      await db.execute('ALTER TABLE sales ADD COLUMN user_name TEXT');
    }
    if (oldVersion < 17) {
      // Remise globale de la vente (montant) ; le total enregistré est déjà remise déduite.
      await db.execute('ALTER TABLE sales ADD COLUMN discount INTEGER NOT NULL DEFAULT 0');
    }
    if (oldVersion < 18) {
      // Panier en cours : conservé si l'application se ferme pendant une vente.
      await _createCartTables(db);
    }
    if (oldVersion < 19) {
      // Clôtures de caisse ; les opérations antérieures à la migration ne sont jamais clôturées.
      await _createClosureTables(db);
      await _saveClosureServiceStart(db);
    }
    if (oldVersion < 20) {
      // Prix d'achat facultatif ; inconnu (null) pour les articles existants.
      await db.execute('ALTER TABLE products ADD COLUMN purchase_price INTEGER');
    }
  }

  static Future<void> _saveClosureServiceStart(Database db) async {
    await db.insert('app_settings', {
      'key': closureServiceStartKey,
      'value': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<void> _createClosureTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cashier_closures (
        id                 TEXT    PRIMARY KEY,
        number             INTEGER NOT NULL,
        shop_id            TEXT    NOT NULL,
        shop_name          TEXT    NOT NULL,
        period_start       TEXT    NOT NULL,
        period_end         TEXT    NOT NULL,
        payments_by_method TEXT    NOT NULL,
        expense            INTEGER NOT NULL,
        refund             INTEGER NOT NULL,
        cash_expense       INTEGER NOT NULL,
        cash_refund        INTEGER NOT NULL,
        sales_count        INTEGER NOT NULL,
        expenses_count     INTEGER NOT NULL,
        expected           INTEGER NOT NULL,
        counted            INTEGER NOT NULL,
        gap                INTEGER NOT NULL,
        reason             TEXT,
        comment            TEXT,
        user_id            TEXT    NOT NULL,
        user_name          TEXT    NOT NULL,
        created_at         TEXT    NOT NULL,
        UNIQUE (shop_id, number)
      )
    ''');
  }

  /// Déduit la source des mouvements existants (migration v13) : motif des ventes et remboursements,
  /// sens des transferts (une seule extrémité renseignée, sans motif). Le reste est manuel.
  static Future<void> backfillMovementSource(DatabaseExecutor db) async {
    await db.execute("UPDATE movements SET source = 'sale' WHERE reason LIKE 'vente #%'");
    await db.execute("UPDATE movements SET source = 'refund' WHERE reason LIKE 'remboursement #%'");
    await db.execute('''
      UPDATE movements SET source = 'transfer'
      WHERE reason IS NULL
        AND ((type = 'stock_in' AND origin IS NOT NULL AND destination IS NULL)
          OR (type = 'stock_out' AND origin IS NULL AND destination IS NOT NULL))
    ''');
  }

  /// Supprimée en v15 ; conservée pour l'enchaînement des migrations depuis une base antérieure à v7.
  static Future<void> _createRecipientsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recipients (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT    NOT NULL
      )
    ''');
  }

  /// Cache des boutiques de destination des transferts (GET /api/shops).
  static Future<void> _createShopDestinationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS shop_destinations (
        id   TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createActivityLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_logs (
        id         TEXT PRIMARY KEY,
        user_id    TEXT,
        username   TEXT,
        action     TEXT NOT NULL,
        details    TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createShopsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS shops (
        id        TEXT    PRIMARY KEY,
        name      TEXT    NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  static Future<void> _createProductsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id               TEXT    PRIMARY KEY,
        name             TEXT    NOT NULL,
        price            REAL    NOT NULL,
        purchase_price   INTEGER,
        quantity         INTEGER NOT NULL DEFAULT 0,
        alert_threshold  INTEGER NOT NULL DEFAULT 0,
        description      TEXT,
        barcode          TEXT,
        created_at       TEXT    NOT NULL DEFAULT '',
        deleted_at       TEXT
      )
    ''');
  }

  static Future<void> _createMovementsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS movements (
        id          TEXT    PRIMARY KEY,
        product_id  TEXT    NOT NULL,
        type        TEXT    NOT NULL,
        quantity    INTEGER NOT NULL,
        origin      TEXT,
        destination TEXT,
        reason      TEXT,
        created_at  TEXT    NOT NULL,
        source      TEXT    NOT NULL DEFAULT 'manual'
      )
    ''');
  }

  static Future<void> _createSalesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id             TEXT    PRIMARY KEY,
        type           TEXT    NOT NULL DEFAULT 'sale',
        status         TEXT    NOT NULL,
        total          INTEGER NOT NULL,
        payment_method TEXT,
        client_id      TEXT,
        created_at     TEXT    NOT NULL,
        user_id        TEXT,
        user_name      TEXT,
        discount       INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  /// Panier en cours (non synchronisé) : ses articles, et une ligne unique pour la remise globale.
  static Future<void> _createCartTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cart_items (
        product_id    TEXT    PRIMARY KEY,
        product_name  TEXT    NOT NULL,
        quantity      INTEGER NOT NULL,
        unit_price    INTEGER NOT NULL,
        reduction     INTEGER NOT NULL DEFAULT 0,
        has_promotion INTEGER NOT NULL DEFAULT 0,
        position      INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cart (
        id       INTEGER PRIMARY KEY CHECK (id = 1),
        discount INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  static Future<void> _createSaleItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        id           TEXT    PRIMARY KEY,
        sale_id      TEXT    NOT NULL,
        product_id   TEXT    NOT NULL,
        product_name TEXT    NOT NULL,
        quantity     INTEGER NOT NULL,
        unit_price   INTEGER NOT NULL,
        reduction    INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  static Future<void> _createClientsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS clients (
        id         TEXT    PRIMARY KEY,
        name       TEXT    NOT NULL,
        phone      TEXT,
        created_at TEXT    NOT NULL,
        deleted_at TEXT
      )
    ''');
  }

  static Future<void> _createExpensesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id             TEXT    PRIMARY KEY,
        amount         INTEGER NOT NULL,
        description    TEXT,
        category       TEXT    NOT NULL,
        created_at     TEXT    NOT NULL,
        sale_id        TEXT,
        payment_method TEXT    NOT NULL DEFAULT 'cash',
        deleted_at     TEXT
      )
    ''');
  }

  static Future<void> _createPaymentsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payments (
        id             TEXT    PRIMARY KEY,
        sale_id        TEXT    NOT NULL,
        amount         INTEGER NOT NULL,
        payment_method TEXT    NOT NULL,
        created_at     TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT    NOT NULL,
        username      TEXT    NOT NULL UNIQUE,
        password_hash TEXT    NOT NULL,
        role          TEXT    NOT NULL DEFAULT 'cashier'
      )
    ''');
  }

  static Future<void> _createSessionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id    INTEGER NOT NULL,
        created_at TEXT    NOT NULL,
        expires_at TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createFirstConfigTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS first_config (
        id            INTEGER PRIMARY KEY,
        configured_at TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createExpenseCategoriesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expense_categories (
        id         TEXT PRIMARY KEY,
        name       TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createTransfersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transfers (
        id           TEXT PRIMARY KEY,
        from_shop    TEXT NOT NULL,
        to_shop      TEXT NOT NULL,
        product_name TEXT NOT NULL,
        quantity     INTEGER NOT NULL,
        status       TEXT NOT NULL DEFAULT 'pending',
        created_at   TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createTransfersSentTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transfers_sent (
        id           TEXT    PRIMARY KEY,
        from_shop    TEXT    NOT NULL,
        to_shop      TEXT    NOT NULL,
        product_name TEXT    NOT NULL,
        quantity     INTEGER NOT NULL,
        status       TEXT    NOT NULL DEFAULT 'sent',
        created_at   TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createTransfersReceivedTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transfers_received (
        id           TEXT    PRIMARY KEY,
        from_shop    TEXT    NOT NULL,
        to_shop      TEXT    NOT NULL,
        product_name TEXT    NOT NULL,
        quantity     INTEGER NOT NULL,
        status       TEXT    NOT NULL DEFAULT 'pending',
        created_at   TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createPromotionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS promotions (
        id         TEXT    PRIMARY KEY,
        type       TEXT    NOT NULL,
        value      INTEGER NOT NULL,
        start_date TEXT    NOT NULL,
        end_date   TEXT    NOT NULL,
        created_at TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createPromotionProductsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS promotion_products (
        promotion_id TEXT NOT NULL,
        product_id   TEXT NOT NULL,
        product_name TEXT NOT NULL,
        PRIMARY KEY (promotion_id, product_id)
      )
    ''');
  }

  static Future<void> _createTransferQueueTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transfer_queue (
        id         TEXT PRIMARY KEY,
        action     TEXT NOT NULL,
        payload    TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createServersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS servers (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        name      TEXT    NOT NULL,
        address   TEXT    NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
