import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/launch.dart';

class LaunchRequest {
  static final String _table = 'launch';

  static Future<Launch?> getLast() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, order: 'id desc');

      if (result.isNotEmpty) {
        return Launch.fromMap(result);
      }

      return null;
    } catch (e) {
      throw CustomException(message: 'Error fetching launcher: $e');
    } finally {
      db.close();
    }
  }

  static Future<void> store(Launch launch) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: launch.toMap());
    } catch (e) {
      throw CustomException(message: 'Error fetching launcher: $e');
    } finally {
      db.close();
    }
  }
}
