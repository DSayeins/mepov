import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/cores/models/transaction_item.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/transaction_item_request.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/entry_request.dart';
import 'package:mepov/cores/request/exist_request.dart';
import 'package:mepov/cores/request/transaction_request.dart';
import 'package:mepov/cores/request/stock_request.dart';

class SaleController {
  Future<void> storeSale(
      List<CartData> carts, Map<String, dynamic> data) async {
    int amount = data['amount']!;
    int net = data['net']!;
    int discount = data['discount']!;
    String transactionType = data['transactionType'];
    String paymentType = data['paymentType'];

    //get last cash register
    var cashier = await CashierRequest.getLast();

    final lastDate = cashier!.date;
    final nowDate = DateTime.now();

    // if now date is recent than last register date, we add a new one
    if (DateTime(nowDate.year, nowDate.month, nowDate.day)
        .isAfter(DateTime(lastDate.year, lastDate.month, lastDate.day))) {
      var tabNumber = cashier.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      cashier = Cashier(
        id: 0,
        number: number,
        date: DateTime.now(),
        amount: 0,
        expense: 0,
      );

      final id = await CashierRequest.store(cashier);
      cashier = await CashierRequest.getOne(id);
    }

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      var stock = await StockRequest.getByProduct(cart.productId);

      await StockRequest.update(
          stock.copyWith(quantity: (stock.quantity - cart.quantity)));

      await ExitRequest.store(
        Exit(
          id: 0,
          stockId: stock.id,
          quantity: cart.quantity,
          type: 'vente',
          date: DateTime.now(),
          destination: 'client',
        ),
      );
    }

    // updating cash register
    CashierRequest.update(
      cashier.copyWith(
        amount: (cashier.amount + net),
      ),
    );

    // store payment
    final transactionId = await TransactionRequest.store(
      Transaction(
        id: 0,
        cashierId: cashier.id,
        brut: amount,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
      ),
    );

    PaymentRequest.store(Payment(
      id: 0,
      transactionId: transactionId,
      amount: amount,
      date: Convert.dateTimeToDate(DateTime.now()),
      type: paymentType,
    ));

    // code to add list of cart
    for (final cart in carts) {
      await TransactionItemRequest.store(
        TransactionItem(
          id: 0,
          productId: cart.productId,
          transactionId: transactionId,
          quantity: cart.quantity,
        ),
      );
    }
  }

  Future<void> storeRefund(
      List<CartData> carts, Map<String, dynamic> data) async {
    int amount = data['amount']!;
    int net = data['net']!;
    int discount = data['discount']!;
    String paymentType = data['paymentType'];
    String transactionType = data['transactionType'];

    //get last cash register
    var cashier = await CashierRequest.getLast();

    final lastDate = cashier!.date;
    final nowDate = DateTime.now();

    // if now date is recent than last register date, we add a new one
    if (DateTime(nowDate.year, nowDate.month, nowDate.day)
        .isAfter(DateTime(lastDate.year, lastDate.month, lastDate.day))) {
      var tabNumber = cashier.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      cashier = Cashier(
        id: 0,
        number: number,
        date: DateTime.now(),
        amount: 0,
        expense: 0,
      );

      final id = await CashierRequest.store(cashier);
      cashier = await CashierRequest.getOne(id);
    }

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      var stock = await StockRequest.getByProduct(cart.productId);

      await StockRequest.update(
          stock.copyWith(quantity: (stock.quantity + cart.quantity)));

      await EntryRequest.store(
        Entry(
          id: 0,
          stockId: stock.id,
          quantity: cart.quantity,
          type: 'remboursement',
          date: DateTime.now(),
          origin: 'client',
        ),
      );
    }

    // updating cash register
    CashierRequest.update(
      cashier.copyWith(
        amount: (cashier.amount - net),
      ),
    );

    // store payment
    final transactionId = await TransactionRequest.store(
      Transaction(
        id: 0,
        cashierId: cashier.id,
        brut: amount,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
      ),
    );

    PaymentRequest.store(Payment(
      id: 0,
      transactionId: transactionId,
      amount: amount,
      date: Convert.dateTimeToDate(DateTime.now()),
      type: paymentType,
    ));

    // code to add list of cart
    for (final cart in carts) {
      await TransactionItemRequest.store(
        TransactionItem(
          id: 0,
          productId: cart.productId,
          transactionId: transactionId,
          quantity: cart.quantity,
        ),
      );
    }
  }

  Future<void> storeCredit(
      List<CartData> carts, Map<String, dynamic> data) async {
    int brut = data['brut']!;
    int net = data['net']!;
    int discount = data['discount']!;
    String paymentType = data['paymentType'];
    String transactionType = data['transactionType'];
    int customerId = data['customerId'];

    //get last cash register
    var cashier = await CashierRequest.getLast();

    final lastDate = cashier!.date;
    final nowDate = DateTime.now();

    // if now date is recent than last register date, we add a new one
    if (DateTime(nowDate.year, nowDate.month, nowDate.day)
        .isAfter(DateTime(lastDate.year, lastDate.month, lastDate.day))) {
      var tabNumber = cashier.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      cashier = Cashier(
        id: 0,
        number: number,
        date: DateTime.now(),
        amount: 0,
        expense: 0,
      );

      final id = await CashierRequest.store(cashier);
      cashier = await CashierRequest.getOne(id);
    }

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      var stock = await StockRequest.getByProduct(cart.productId);

      await StockRequest.update(
          stock.copyWith(quantity: (stock.quantity - cart.quantity)));

      await ExitRequest.store(
        Exit(
          id: 0,
          stockId: stock.id,
          quantity: cart.quantity,
          type: 'crédit',
          date: DateTime.now(),
          destination: 'client',
        ),
      );
    }

    // store payment
    final transactionId = await TransactionRequest.store(
      Transaction(
        id: 0,
        cashierId: cashier.id,
        customerId: customerId,
        brut: brut,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
      ),
    );

    PaymentRequest.store(Payment(
      id: 0,
      transactionId: transactionId,
      amount: net,
      date: Convert.dateTimeToDate(DateTime.now()),
      type: paymentType,
    ));

    // code to add list of transaction item
    for (final cart in carts) {
      await TransactionItemRequest.store(
        TransactionItem(
          id: 0,
          productId: cart.productId,
          transactionId: transactionId,
          quantity: cart.quantity,
        ),
      );
    }
  }
}
