import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/product.dart';

class SaleProductRequest {
  static Future<List<Product>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query("select * from products order by name");
      final data = result.rows;

      return data.map((value) => Product.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
