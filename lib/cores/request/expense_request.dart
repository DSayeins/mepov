import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';

class ExpenseRequest {
  static final _table = 'expenses';

  static Future<List<Expense>> getAllByCashier(int id) async {
    final db = MysqlUtilsConfig.init();
    try {
      final result = await db.getAll(
          table: _table, where: {'cashier_id': id}, order: 'id desc');
      return result.map((map) => Expense.fromMap(map)).toList();
    } catch (e) {
      throw CustomException(message: 'Error fetching expenses by cashier: $e');
    } finally {
      db.close();
    }
  }

  static Future<List<Expense>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table, order: 'id desc');
      return result.map((map) => Expense.fromMap(map)).toList();
    } catch (e) {
      throw CustomException(message: 'Error fetching expenses by cashier: $e');
    } finally {
      db.close();
    }
  }

  static Future<void> store(Expense expense) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: expense.toMap());
    } catch (e) {
      throw CustomException(message: 'Error fetching expenses by cashier: $e');
    } finally {
      db.close();
    }
  }

  static Future<void> delete(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'id': id});
    } catch (e) {
      throw CustomException(message: 'Error fetching expenses by cashier: $e');
    } finally {
      db.close();
    }
  }

  static Future<Expense?> getById(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'id': id});

      if (result.isEmpty) {
        return Expense.fromMap(result);
      }

      return null;
    } catch (e) {
      throw CustomException(message: 'Error fetching expenses by cashier: $e');
    } finally {
      db.close();
    }
  }
}
