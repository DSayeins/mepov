import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/product.dart';

class ProductRequest {
  static final _table = 'products';

  static Future<List<Product>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table, order: 'name');
      return result.map((value) => Product.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Product product) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(table: _table, updateData: product.toMap(), where: {'id': product.id});
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<int> store(Product product) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id = await db.insert(table: _table, insertData: product.toMap());

      return id.toInt();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Product?> getSame(Product product) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(
        table: _table,
        where: {'name': product.name, 'description': product.description, 'barcode': product.barcode},
      );

      if (result.isNotEmpty) {
        return Product.fromMap(result);
      }

      return null;
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Product> getById(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'id': id});

      return Product.fromMap(result);
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Product?> getLast() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table, order: 'id desc', limit: 1);

      if (result.isNotEmpty) {
        return Product.fromMap(result.first);
      }

      return null;
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> delete(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'id': id});
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Product>> getOutofstock() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query("select * from products where quantity<alert+10");
      final rows = result.rows;

      return rows.map((row) => Product.fromMap(row)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }
}
