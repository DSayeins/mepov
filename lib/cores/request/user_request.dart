import 'package:bcrypt/bcrypt.dart';
import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/user.dart';

class UserRequest {
  static final String _table = 'users';

  static Future<User> getById(int userId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'id': userId});
      return User.fromMap(result);
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<User?> login(User user) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'username': user.username});

      if (result.isNotEmpty) {
        final isset = User.fromMap(result);
        if (BCrypt.checkpw(user.password, isset.password)) {
          return isset;
        }

        return null;
      }

      return null;
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<void> store(User user) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: user.toMap());
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<void> update(User user) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(table: _table, updateData: user.toMap(), where: {'id': user.id});
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<void> delete(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'id': id});
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<User?> getByUsername(String username) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'username': username});

      if (result.isNotEmpty) {
        return User.fromMap(result);
      }

      return null;
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<List<User>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final rows = await db.getAll(table: _table, order: 'name');
      return rows.map((row) => User.fromMap(row)).toList();
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }
}
