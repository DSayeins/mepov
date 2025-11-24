import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/models/transaction_history.dart';

class TransactionHistoryRequest {
  static Future<List<TransactionHistory>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
        "select customers.firstname, customers.lastname, users.name as username, transactions.* from transactions left join customers on transactions.customerId=customers.id left join users on transactions.userId=users.id order by id desc",
      );

      final rows = result.rows;

      return rows.map((row) => TransactionHistory.fromMap(row)).toList();
    } on Exception catch (e) {
      throw Exception(e.toString());
    } finally {
      await db.close();
    }
  }

  static Future<TransactionHistory> getOne(int transactionId) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
        "select customers.firstname, customers.lastname, users.name as username, transactions.* from transactions left join customers on transactions.customerId=customers.id left join users on transactions.userId=users.id where transactions.id=$transactionId order by id desc",
      );

      final row = result.rows.first;

      return TransactionHistory.fromMap(row);
    } on Exception catch (e) {
      throw Exception(e.toString());
    } finally {
      await db.close();
    }
  }
}
