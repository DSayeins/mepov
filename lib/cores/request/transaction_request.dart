import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/transaction.dart';

class TransactionRequest {
  static final _table = 'transactions';

  static Future<int> store(Transaction transaction) async {
    final db = MysqlUtilsConfig.init();

    try {
      final id =
          await db.insert(table: _table, insertData: transaction.toMap());
      return id.toInt();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<void> update(Transaction transaction) async {
    final db = MysqlUtilsConfig.init();

    try {
      await db.update(
          table: _table,
          updateData: transaction.toMap(),
          where: {'id': transaction.id});
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Transaction> getlast() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, order: 'id desc');
      return Transaction.fromMap(result);
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<Transaction> getOne(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getOne(table: _table, where: {'id': id});
      return Transaction.fromMap(result);
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<Transaction>> getAllByCashRegister(int id) async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.getAll(table: _table, where: {'id': id});
      return result.map((value) => Transaction.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
  }

  static Future<List<BestSeller>> getBestSellers() async {
    final db = MysqlUtilsConfig.init();

    try {
      final result = await db.query(
          "select products.name, products.description, sum(carts.quantity) as quantity from products inner join");
      final rows = result.rowsAssoc;
      return rows.map((value) => BestSeller.fromMap(value)).toList();
    } catch (e) {
      throw CustomException(message: "message: $e");
    } finally {
      await db.close();
    }
    // final list = await _request.getAll(
    //   columns: [
    //     'products.name',
    //     'products.description',
    //     'sum(carts.quantity) as quantity',
    //   ],
    //   joins: [
    //     'inner join products on carts.product_id=products.id',
    //     'inner join payments on carts.payment_id=payments.id',
    //     'inner join cash_registers on payments.cash_register_id=cash_registers.id',
    //   ],
    //   groupBy: 'products.name',
    // );

    // return list.map((map) => BestSeller.fromMap(map)).toList();
  }
}
