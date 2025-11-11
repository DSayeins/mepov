import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/transaction_item.dart';

class TransactionItemRequest {
  static final _table = 'transaction_items';

  static Future<int> store(TransactionItem transactionItem) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id =
          await db.insert(table: _table, insertData: transactionItem.toMap());
      return id.toInt();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
