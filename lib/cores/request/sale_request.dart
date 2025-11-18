import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/cores/models/transaction_item.dart';

class SaleRequest {
  static Future<void> storeCredit(
      List<CartData> carts, Map<String, dynamic> data, Cashier cashier) async {
    final db = MysqlUtilsConfig.init();

    try {
      int brut = data['brut']!;
      int net = data['net']!;
      int discount = data['discount']!;
      String transactionType = data['transactionType'];
      int customerId = data['customerId'];

      await db.startTrans();

      // updating stocks quantity and adding an action to history
      for (var cart in carts) {}

      final transaction = Transaction(
        id: 0,
        customerId: customerId,
        brut: brut,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
        status: 'encours',
        description: '',
      );

      // store transaction
      final transactionId = await db.insert(
        table: 'transactions',
        insertData: transaction.toMap(),
      );

      // code to add list of transaction item
      for (final cart in carts) {
        final item = TransactionItem(
          id: 0,
          productId: cart.productId,
          transactionId: transactionId.toInt(),
          quantity: cart.quantity,
        );

        await db.insert(
          table: 'transaction_items',
          insertData: item.toMap(),
        );
      }

      await db.commit();
    } catch (e) {
      throw CustomException(message: e.toString());
    } finally {
      await db.close();
    }
  }
}
