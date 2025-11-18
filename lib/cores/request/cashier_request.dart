import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';

class CashierRequest {
  static final _table = "cashiers";

  static Future<int> store(Cashier register) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id = await db.insert(
        table: _table,
        insertData: register.toMap(),
      );

      return id.toInt();
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<void> update(Cashier register) async {
    final db = MysqlUtilsConfig.init();
    try {
      await db.update(
        table: _table,
        updateData: register.toMap(),
        where: {'id': register.id},
      );
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<Cashier> getLast() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, order: 'id desc');

      if (result.isNotEmpty) {
        return Cashier.fromMap(result);
      }

      final id = await store(Cashier(
        id: 0,
        number: 'CASH-1',
        date: DateTime.now(),
        amount: 0,
        expense: 0,
      ));

      return await getOne(id);
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<List<Cashier>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table, order: 'date desc');
      return result.map((value) => Cashier.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<List<DetailDataToExport>> getAllDetail(
      DateTime? start, DateTime? end) async {
    Map<String, dynamic> conditions = {};

    if (start != null && end == null) {
      conditions = {
        'cash_registers.date': ['>=', start]
      };
    } else if (start == null && end != null) {
      conditions = {
        'cash_registers.date': ['<=', end]
      };
    } else if (start != null && end != null) {
      conditions = {
        'cash_registers.date': ['between', start, end]
      };
    } else {
      conditions = {};
    }

    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(
        table:
            "products.name as product, sum(carts.quantity) as quantity, sum(carts.total) as amount",
        where: conditions,
      );

      return result.map((value) => DetailDataToExport.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<Cashier> getOne(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(
        table: _table,
        where: {'id': id},
        order: 'id desc',
      );

      return Cashier.fromMap(result);
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }
}
