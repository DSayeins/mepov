import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/cores/models/transaction_item.dart';
import 'package:mepov/cores/request/stock_request.dart';

class SaleRequest {
  static Future<void> storeCredit(
      List<CartData> carts, Map<String, dynamic> data, Cashier cashier) async {
    final db = MysqlUtilsConfig.init();

    try {
      int brut = data['brut']!;
      int net = data['net']!;
      int discount = data['discount']!;
      String paymentType = data['paymentType'];
      String transactionType = data['transactionType'];
      int customerId = data['customerId'];

      await db.startTrans();

      // updating stocks quantity and adding an action to history
      for (var cart in carts) {
        var stock = await StockRequest.getByProduct(cart.productId);

        final newStock =
            stock.copyWith(quantity: stock.quantity - cart.quantity);

        await db.update(
          table: 'stocks',
          updateData: newStock.toMap(),
          where: {'id': stock.id},
        );

        final exit = Exit(
          id: 0,
          stockId: stock.id,
          quantity: cart.quantity,
          type: 'crédit',
          date: DateTime.now(),
          destination: 'client',
        );

        await db.insert(table: 'exits', insertData: exit.toMap());
      }

      final transaction = Transaction(
        id: 0,
        cashierId: cashier.id,
        customerId: customerId,
        brut: brut,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
      );

      // store transaction
      final transactionId = await db.insert(
        table: 'transactions',
        insertData: transaction.toMap(),
      );

      final payment = Payment(
        id: 0,
        transactionId: transactionId.toInt(),
        amount: net,
        date: Convert.dateTimeToDate(DateTime.now()),
        type: paymentType,
      );

      // store payment
      await db.insert(
        table: 'payments',
        insertData: payment.toMap(),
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
