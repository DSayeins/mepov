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
