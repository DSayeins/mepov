import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/session.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LaunchLocalDatasource {
  const LaunchLocalDatasource(this._db);

  final Database _db;

  Future<Server?> getActiveServer() async {
    final rows = await _db.query('servers', where: 'is_active = ?', whereArgs: [1], limit: 1);
    if (rows.isEmpty) return null;
    return Server.fromMap(rows.first);
  }

  Future<bool> hasUsers() async {
    final result = await _db.rawQuery('SELECT COUNT(*) as count FROM users');
    return (result.first['count'] as int) > 0;
  }

  Future<bool> hasActiveShop() async {
    final rows = await _db.query('shops', where: 'is_active = ?', whereArgs: [1], limit: 1);
    return rows.isNotEmpty;
  }

  Future<bool> hasFirstConfig() async {
    final rows = await _db.query('first_config', limit: 1);
    return rows.isNotEmpty;
  }

  Future<void> markFirstConfig() async {
    await _db.insert('first_config', {'id': 1, 'configured_at': DateTime.now().toIso8601String()});
  }

  Future<User?> getActiveUser(int userId) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [userId], limit: 1);
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<Shop?> getActiveShop() async {
    final rows = await _db.query('shops', where: 'is_active = ?', whereArgs: [1], limit: 1);
    if (rows.isEmpty) return null;
    return Shop.fromMap(rows.first);
  }

  /// Retourne la session active si elle existe et n'est pas expirée.
  Future<Session?> getActiveSession() async {
    final now = DateTime.now().toIso8601String();
    final rows = await _db.query(
      'sessions',
      where: 'expires_at > ?',
      whereArgs: [now],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Session.fromMap(rows.first);
  }
}
