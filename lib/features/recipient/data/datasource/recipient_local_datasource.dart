import 'package:mepov/features/recipient/domain/models/recipient.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class RecipientLocalDatasource {
  const RecipientLocalDatasource(this._db);

  final Database _db;

  Future<List<Recipient>> getAll() async {
    final rows = await _db.query('recipients', orderBy: 'name ASC');
    return rows.map(Recipient.fromMap).toList();
  }

  Future<void> insert(String name) async {
    await _db.insert('recipients', {'name': name});
  }

  Future<void> delete(int id) async {
    await _db.delete('recipients', where: 'id = ?', whereArgs: [id]);
  }
}
