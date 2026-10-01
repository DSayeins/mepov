import 'package:bcrypt/bcrypt.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AuthLocalDatasource {
  const AuthLocalDatasource(this._db);

  final Database _db;

  Future<User?> authenticate(String username, String password) async {
    final rows = await _db.query('users', where: 'username = ?', whereArgs: [username]);
    if (rows.isEmpty) return null;
    final user = User.fromMap(rows.first);
    return BCrypt.checkpw(password, user.passwordHash) ? user : null;
  }

  Future<void> clearSession() async {
    await _db.delete('sessions');
  }

  Future<void> createSession(int userId) async {
    final now = DateTime.now();
    await _db.transaction((txn) async {
      await txn.delete('sessions');
      await txn.insert('sessions', {
        'user_id': userId,
        'created_at': now.toIso8601String(),
        'expires_at': now.add(const Duration(hours: 8)).toIso8601String(),
      });
    });
  }
}
