import 'package:mepov/cores/models/shop.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ShopLocalDatasource {
  const ShopLocalDatasource(this._db);

  final Database _db;

  Future<List<Shop>> getAll() async {
    final rows = await _db.query('shops');
    return rows.map(Shop.fromMap).toList();
  }

  Future<void> saveAll(List<Shop> shops) async {
    final batch = _db.batch();
    for (final shop in shops) {
      batch.insert('shops', {'id': shop.id, 'name': shop.name}, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<void> clear() async {
    await _db.delete('shops');
  }
}
