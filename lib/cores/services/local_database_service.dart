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

    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await _createServersTable(db);
    await _createShopsTable(db);
    await _createProductsTable(db);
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
