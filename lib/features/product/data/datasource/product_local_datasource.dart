import 'package:mepov/cores/models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ProductLocalDatasource {
  const ProductLocalDatasource(this._db);

  final Database _db;

  Future<List<Product>> getAll() async {
    final rows = await _db.query('products');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> getById(int id) async {
    final rows = await _db.query('products', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> save(Product product) async {
    await _db.insert('products', product.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveAll(List<Product> products) async {
    final batch = _db.batch();
    for (final product in products) {
      batch.insert('products', product.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<void> delete(int id) async {
    await _db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clear() async {
    await _db.delete('products');
  }
}
