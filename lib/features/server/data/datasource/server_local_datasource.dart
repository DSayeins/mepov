import 'package:mepov/cores/models/server.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ServerLocalDatasource {
  const ServerLocalDatasource(this._db);

  final Database _db;

  Future<Server?> getActiveServer() async {
    final rows = await _db.query('servers', where: 'is_active = ?', whereArgs: [1], limit: 1);
    if (rows.isEmpty) return null;
    return Server.fromMap(rows.first);
  }

  Future<List<Server>> getAll() async {
    final rows = await _db.query('servers');
    return rows.map(Server.fromMap).toList();
  }

  Future<void> add(Server server) async {
    await _db.insert('servers', server.toMap());
  }

  Future<void> activate(int id) async {
    await _db.transaction((txn) async {
      await txn.update('servers', {'is_active': 0});
      await txn.update('servers', {'is_active': 1}, where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> update(Server server) async {
    await _db.update('servers', server.toMap(), where: 'id = ?', whereArgs: [server.id]);
  }

  Future<void> delete(int id) async {
    await _db.delete('servers', where: 'id = ?', whereArgs: [id]);
  }
}
