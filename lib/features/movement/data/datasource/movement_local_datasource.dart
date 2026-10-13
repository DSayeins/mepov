import 'package:mepov/cores/error/stock_exception.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class MovementLocalDatasource {
  const MovementLocalDatasource(this._db);

  final Database _db;

  Future<List<Movement>> getByProduct(String productId) async {
    final rows = await _db.query(
      'movements',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Movement.fromMap).toList();
  }

  /// Lève [InsufficientStockException] si une sortie dépasse le stock ; rien n'est alors écrit.
  Future<void> create(Movement movement) async {
    await _db.transaction((txn) async {
      if (movement.type == MovementType.stockOut) {
        final rows = await txn.query('products', columns: ['quantity'], where: 'id = ?', whereArgs: [movement.productId]);
        final available = rows.isEmpty ? 0 : rows.first['quantity'] as int;
        if (movement.quantity > available) throw InsufficientStockException(available);
      }

      await txn.insert('movements', {...movement.toMap(), 'id': movement.id});

      final sql = switch (movement.type) {
        MovementType.stockIn => 'UPDATE products SET quantity = quantity + ? WHERE id = ?',
        MovementType.stockOut => 'UPDATE products SET quantity = quantity - ? WHERE id = ?',
        MovementType.adjustment => 'UPDATE products SET quantity = ? WHERE id = ?',
      };

      await txn.rawUpdate(sql, [movement.quantity, movement.productId]);
    });
  }

  Future<void> update(Movement movement) async {
    await _db.update('movements', movement.toMap(), where: 'id = ?', whereArgs: [movement.id]);
  }

  Future<Shop?> getActiveShop() async {
    final rows = await _db.query('shops', where: 'is_active = 1', limit: 1);
    if (rows.isEmpty) return null;
    return Shop.fromMap(rows.first);
  }

  Future<void> deleteByProduct(int productId) async {
    await _db.delete('movements', where: 'product_id = ?', whereArgs: [productId]);
  }

  Future<void> delete(int id) async {
    await _db.delete('movements', where: 'id = ?', whereArgs: [id]);
  }
}
