import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/sale.dart';

class DashboardRequest {
  static Future<List<Sale>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query("select * from sales order by id desc limit 15");
      final rows = result.rows;

      return rows.map((row) => Sale.fromMap(row)).toList();
    } catch (e) {
      throw CustomException(message: 'Error fetching expenses by cashier: $e');
    } finally {
      db.close();
    }
  }
}
