import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/sale_product.dart';

class SaleProductRequest {
  static Future<List<SaleProduct>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
          "select products.*, stocks.quantity, stocks.price from products inner join stocks on stocks.productId=products.id");
      final data = result.rows;

      return data.map((value) => SaleProduct.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
