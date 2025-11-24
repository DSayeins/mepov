import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/sale_item.dart';

class SaleItemRequest {
  static final _table = 'sale_items';

  static Future<int> store(SaleItem saleItem) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id = await db.insert(table: _table, insertData: saleItem.toMap());
      return id.toInt();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
