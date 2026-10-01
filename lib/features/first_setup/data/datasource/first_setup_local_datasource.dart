import 'package:bcrypt/bcrypt.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FirstSetupLocalDatasource {
  const FirstSetupLocalDatasource(this._db);

  final Database _db;

  Future<void> createAdminUser(String name, String username, String password) async {
    final passwordHash = BCrypt.hashpw(password, BCrypt.gensalt());
    await _db.insert('users', {
      'name':          name,
      'username':      username,
      'password_hash': passwordHash,
      'role':          UserRole.admin.toDb(),
    });
  }

  Future<void> saveServer(Server server) async {
    await _db.transaction((txn) async {
      await txn.update('servers', {'is_active': 0});
      await txn.insert('servers', server.toMap());
    });
  }

  Future<void> saveShop(Shop shop) async {
    await _db.transaction((txn) async {
      await txn.update('shops', {'is_active': 0});
      await txn.insert('shops', {'id': shop.id, 'name': shop.name, 'is_active': 1});
    });
  }

  Future<void> markConfigured() async {
    await _db.insert('first_config', {'id': 1, 'configured_at': DateTime.now().toIso8601String()});
  }
}
