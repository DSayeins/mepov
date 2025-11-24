import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/payment.dart';

class PaymentRequest {
  static final _table = 'payments';

  static Future<int> store(Payment payment) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id = await db.insert(table: _table, insertData: payment.toMap());
      return id.toInt();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Payment payment) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(table: _table, updateData: payment.toMap(), where: {'id': payment.id});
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

  static Future<List<Payment>> getAllByCashier(int cashierId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final rows = await db.getAll(table: _table, where: {'cashierId': cashierId});

      return rows.map((row) => Payment.fromMap(row)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Payment>> getAllBySale(int saleId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final rows = await db.getAll(table: _table, where: {'saleId': saleId});

      return rows.map((row) => Payment.fromMap(row)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
