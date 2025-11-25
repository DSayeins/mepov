import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/session.dart';

class SessionRequest {
  static final String _table = 'sessions';

  static Future<Session?> getLast() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, order: 'id DESC');
      if (result.isNotEmpty) {
        return Session.fromMap(result);
      }
      return null;
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<Session?> getByUser(int userId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'userId': userId});

      if (result.isNotEmpty) {
        return Session.fromMap(result);
      }

      return null;
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<void> store(Session session) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: session.toMap());
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Session session) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(table: _table, updateData: session.toMap(), where: {'id': session.id});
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
}
