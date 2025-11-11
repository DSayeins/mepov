import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/credit.dart';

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
}
