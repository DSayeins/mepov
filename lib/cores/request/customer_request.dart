import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/customer.dart';

class CustomerRequest {
  static final _table = 'customers';

  static Future<List<Customer>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table);
      return result.map((value) => Customer.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<int> store(Customer customer) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id = await db.insert(
        table: _table,
        insertData: customer.toMap(),
      );

      return id.toInt();
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<void> update(Customer customer) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(
        table: _table,
        updateData: customer.toMap(),
        where: {'id': customer.id},
      );
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<void> delete(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(
        table: _table,
        where: {'id': id},
      );
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }

  static Future<Customer?> getCustomer(Customer customer) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(
        table: _table,
        where: {
          'firstname': customer.firstname,
          'lastname': customer.firstname,
          'phone': customer.phone,
        },
      );

      if (result.isEmpty) {
        return null;
      }

      return Customer.fromMap(result);
    } catch (e) {
      throw CustomException(message: "Message: $e");
    } finally {
      db.close();
    }
  }
}
