import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LocalDatabaseService {
  LocalDatabaseService._();

  static Database? _db;

  static Future<Database> get db async => _db ??= await _init();

  static Future<Database> _init() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final path = join(await getDatabasesPath(), 'mepov.db');

    return openDatabase(path, version: 7, onCreate: _onCreate, onUpgrade: _onUpgrade);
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
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createShopsTable(db);
      await _createProductsTable(db);
    }
    if (oldVersion < 3) {
      await _createMovementsTable(db);
    }
    if (oldVersion < 4) {
      await _createSalesTable(db);
      await _createSaleItemsTable(db);
    }
    if (oldVersion < 5) {
      await _createClientsTable(db);
    }
    if (oldVersion < 6) {
      await db.execute(
        "ALTER TABLE sales ADD COLUMN type TEXT NOT NULL DEFAULT 'sale'",
      );
    }
    if (oldVersion < 7) {
      await _createExpensesTable(db);
    }
  }

  static Future<void> _createShopsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS shops (
        id   INTEGER PRIMARY KEY,
        name TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createProductsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        name             TEXT    NOT NULL,
        price            REAL    NOT NULL,
        quantity         INTEGER NOT NULL DEFAULT 0,
        alert_threshold  INTEGER NOT NULL DEFAULT 0,
        description      TEXT,
        barcode          TEXT
      )
    ''');
  }

  static Future<void> _createMovementsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS movements (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id  INTEGER NOT NULL,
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
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        shop_id        INTEGER NOT NULL,
        type           TEXT    NOT NULL DEFAULT 'sale',
        status         TEXT    NOT NULL,
        total          INTEGER NOT NULL,
        payment_method TEXT,
        client_id      INTEGER,
        created_at     TEXT    NOT NULL
      )
    ''');
  }

  static Future<void> _createSaleItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id      INTEGER NOT NULL,
        product_id   INTEGER NOT NULL,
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
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        name  TEXT    NOT NULL,
        phone TEXT
      )
    ''');
  }

  static Future<void> _createExpensesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id          INTEGER PRIMARY KEY,
        shop_id     INTEGER NOT NULL,
        amount      INTEGER NOT NULL,
        description TEXT    NOT NULL,
        category    TEXT    NOT NULL,
        date        TEXT    NOT NULL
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
        is_active INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
