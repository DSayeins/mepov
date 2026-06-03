import 'package:mepov/cores/models/server.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LaunchLocalDatasource {
  const LaunchLocalDatasource(this._db);

  final Database _db;

  Future<Server?> getActiveServer() async {
    final rows = await _db.query('servers', where: 'is_active = ?', whereArgs: [1], limit: 1);
    if (rows.isEmpty) return null;
    return Server.fromMap(rows.first);
  }
}
