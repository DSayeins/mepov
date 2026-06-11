import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LocalDatabaseService {
  LocalDatabaseService._();

  static Database? _db;

  static Future<Database> get db async => _db ??= await _init();

  static Future<Database> _init() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'mepov.db');

    debugPrint('Database path: $path');

    return openDatabase(path, version: 2, onCreate: _onCreate, onUpgrade: _onUpgrade);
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
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createExpenseCategoriesTable(db);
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
        quantity         INTEGER NOT NULL DEFAULT 0,
        alert_threshold  INTEGER NOT NULL DEFAULT 0,
        description      TEXT,
        barcode          TEXT,
        created_at       TEXT    NOT NULL DEFAULT ''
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
        created_at  TEXT    NOT NULL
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
        created_at     TEXT    NOT NULL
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
        created_at TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createExpensesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id          TEXT    PRIMARY KEY,
        amount      INTEGER NOT NULL,
        description TEXT,
        category    TEXT    NOT NULL,
        created_at  TEXT    NOT NULL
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
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        name      TEXT    NOT NULL,
        pin_hash  TEXT    NOT NULL,
        role      TEXT    NOT NULL DEFAULT 'cashier'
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

  static Future<void> _createServersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS servers (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        name      TEXT    NOT NULL,
        address   TEXT    NOT NULL,
        port      INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        email     TEXT,
        password  TEXT
      )
    ''');
  }
}
