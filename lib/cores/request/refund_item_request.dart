import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/refund_item.dart';

class RefundItemRequest {
  static final String _table = 'refund_items';

  static Future<void> store(RefundItem refundItem) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: refundItem.toMap());
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      db.close();
    }
  }

  static Future<void> update(RefundItem refundItem) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(
        table: _table,
        updateData: refundItem.toMap(),
        where: {'id': refundItem.id},
      );
    } catch (e) {
      throw CustomException(message: "message: $e");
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
      throw CustomException(message: "message: $e");
    } finally {
      db.close();
    }
  }
}
