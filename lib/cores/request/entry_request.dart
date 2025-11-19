import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/entry.dart';

class EntryRequest {
  static final String _table = "entries";

  static Future<void> store(Entry entry) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: entry.toMap());
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Entry entry) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(
        table: _table,
        updateData: entry.toMap(),
        where: {'id': entry.id},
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

  static Future<void> deleteByProduct(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'productId': id});
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Entry>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table);
      return result.map((value) => Entry.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Entry>> getAllByProduct(int productId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(
          table: _table, where: {'productId': productId}, order: "date desc");
      return result.map((value) => Entry.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Entry?> getById(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'id': id});
      if (result.isEmpty) return null;
      return Entry.fromMap(result);
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
