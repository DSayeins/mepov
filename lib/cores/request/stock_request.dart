import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/models/stock_data.dart';

class StockRequest {
  static final _table = 'stocks';

  static Future<void> store(Stock stock) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.insert(table: _table, insertData: stock.toMap());
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<List<StockData>> getAll() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
          "select products.name, products.description, products.barcode, stocks.* from stocks inner join products on stocks.productId=products.id order by name ASC");

      final rows = result.rows;

      return rows.map((map) => StockData.fromMap(map)).toList();
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<Stock?> getByProduct(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'product_id': id});

      if (result.isNotEmpty) {
        return Stock.fromMap(result);
      }
      return null;
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<Stock?> getById(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'product_id': id});

      if (result.isNotEmpty) {
        return Stock.fromMap(result);
      }
      return null;
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<void> add(Stock stock, Entry entry) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.startTrans();

      await db.update(
        table: _table,
        updateData: stock.toMap(),
        where: {'id': stock.id},
      );

      await db.insert(table: 'entries', insertData: entry.toMap());

      await db.commit();
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<void> retrieve(Stock stock, Exit exit) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.startTrans();

      await db.update(
        table: _table,
        updateData: stock.toMap(),
        where: {'id': stock.id},
      );

      await db.insert(table: 'exits', insertData: exit.toMap());

      await db.commit();
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Stock stock) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(
        table: _table,
        updateData: stock.toMap(),
        where: {'id': stock.id},
      );
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  static Future<void> delete(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.delete(table: _table, where: {'id': id});
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }

  // Todo: a reprendre
  static Future<List<Stock>> outOfStock(int limit) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(
        table: _table,
        where: {
          'quantity': ['<=', limit]
        },
      );

      return result.map((map) => Stock.fromMap(map)).toList();
    } catch (e) {
      throw Exception('message: $e');
    } finally {
      await db.close();
    }
  }
}
