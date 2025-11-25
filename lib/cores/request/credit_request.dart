import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/credit.dart';
import 'package:mepov/cores/models/credit_data.dart';

class CreditRequest {
  static final _table = 'credits';

  static Future<int> store(Credit borrow) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id = await db.insert(table: _table, insertData: borrow.toMap());
      return id.toInt();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<CreditData>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
        "select customers.firstname, customers.lastname, customers.phone, sales.* from sales inner join customers on customers.id=sales.customerId where sales.type='crédit' order by date desc, sales.remain desc",
      );

      final rows = result.rows;

      return rows.map((row) => CreditData.fromMap(row)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<CreditData> getOne(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
        "select customers.firstname, customers.lastname, customers.phone, sales.* from sales inner join customers on customers.id=sales.customerId where sales.id=$id",
      );

      final rows = result.rows;

      return CreditData.fromMap(rows.first);
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
