import 'package:mepov/cores/models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ProductLocalDatasource {
  const ProductLocalDatasource(this._db);

  final Database _db;

  Future<List<Product>> getAll() async {
    final rows = await _db.query('products');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> getById(String id) async {
    final rows = await _db.query('products', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> create(Product product) async {
    await _db.insert('products', {...product.toMap(), 'id': product.id}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Retourne le premier produit dont le nom correspond (insensible à la casse)
  /// ou dont le code-barres correspond, en excluant [excludeId] si fourni.
  /// Retourne `null` si aucun doublon n'est trouvé.
  Future<Product?> findSimilar({required String name, String? barcode, String? excludeId}) async {
    final conditions = StringBuffer('LOWER(name) = ?');
    final args = <dynamic>[name.toLowerCase()];

    if (barcode != null) {
      conditions.write(' OR barcode = ?');
      args.add(barcode);
    }
    if (excludeId != null) {
      final rows = await _db.rawQuery(
        'SELECT * FROM products WHERE (${conditions.toString()}) AND id != ? LIMIT 1',
        [...args, excludeId],
      );
      if (rows.isEmpty) return null;
      return Product.fromMap(rows.first);
    }

    final rows = await _db.query(
      'products',
      where: conditions.toString(),
      whereArgs: args,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> update(Product product) async {
    await _db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  }

  Future<void> delete(String id) async {
    await _db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
