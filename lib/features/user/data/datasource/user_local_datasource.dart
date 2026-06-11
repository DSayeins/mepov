import 'package:bcrypt/bcrypt.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class UserLocalDatasource {
  const UserLocalDatasource(this._db);

  final Database _db;

  Future<List<User>> getAll() async {
    final rows = await _db.query('users', orderBy: 'name ASC');
    return rows.map(User.fromMap).toList();
  }

  Future<User> create(String name, String pin, UserRole role) async {
    final pinHash = BCrypt.hashpw(pin, BCrypt.gensalt());
    final id = await _db.insert('users', {
      'name':     name,
      'pin_hash': pinHash,
      'role':     role.toDb(),
    });
    return User(id: id, name: name, pinHash: pinHash, role: role);
  }

  Future<User?> authenticate(String pin) async {
    final rows = await _db.query('users');
    for (final row in rows) {
      final user = User.fromMap(row);
      if (BCrypt.checkpw(pin, user.pinHash)) return user;
    }
    return null;
  }

  Future<void> delete(int id) async {
    await _db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> hasUsers() async {
    final result = await _db.rawQuery('SELECT COUNT(*) as c FROM users');
    return (result.first['c'] as int) > 0;
  }

  Future<void> createSession(int userId) async {
    final now = DateTime.now();
    await _db.transaction((txn) async {
      await txn.delete('sessions');
      await txn.insert('sessions', {
        'user_id':    userId,
        'created_at': now.toIso8601String(),
        'expires_at': now.add(const Duration(hours: 8)).toIso8601String(),
      });
    });
  }
}
