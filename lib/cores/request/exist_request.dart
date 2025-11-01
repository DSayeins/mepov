import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/exit.dart';

class ExitRequest {
  static final String _table = "exits";

  static Future<void> store(Exit exit) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: exit.toMap());
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Exit exit) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(
        table: _table,
        updateData: exit.toMap(),
        where: {'id': exit.id},
      );
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> delete(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'id': id});
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> deleteByStock(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'stockId': id});
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Exit>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table);
      return result.map((value) => Exit.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Exit>> getAllByStock(int stockId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result =
          await db.getAll(table: _table, where: {'stockId': stockId});
      return result.map((value) => Exit.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Exit?> getById(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'id': id});
      if (result.isEmpty) return null;
      return Exit.fromMap(result);
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
