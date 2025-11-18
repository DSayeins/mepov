import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/cores/models/transaction_item.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:mepov/cores/request/transaction_item_request.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/entry_request.dart';
import 'package:mepov/cores/request/exist_request.dart';
import 'package:mepov/cores/request/transaction_request.dart';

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

    final nowDate = Convert.dateTimeToDate(DateTime.now());
    final lastDate = Convert.dateTimeToDate(cashier.date);

    // if now date is recent than last register date, we add a new one
    if (nowDate.isAfter(lastDate)) {
      var tabNumber = cashier.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      cashier = Cashier(
        id: 0,
        number: number,
        date: nowDate,
        amount: 0,
        expense: 0,
      );

      final id = await CashierRequest.store(cashier);
      cashier = await CashierRequest.getOne(id);
    }

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {}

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
        brut: amount,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
        status: 'payer',
        description: '',
      ),
    );

    PaymentRequest.store(Payment(
      id: 0,
      transactionId: transactionId,
      cashierId: cashier.id,
      amount: net,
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

    final lastDate = cashier.date;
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
    for (var cart in carts) {}

    // updating cash register
    CashierRequest.update(
      cashier.copyWith(
        amount: (cashier.amount - net),
        expense: (cashier.expense + net),
      ),
    );

    // store payment
    final transactionId = await TransactionRequest.store(
      Transaction(
        id: 0,
        brut: amount,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
        status: 'payer',
        description: '',
      ),
    );

    PaymentRequest.store(Payment(
      id: 0,
      transactionId: transactionId,
      cashierId: cashier.id,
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
    //get last cash register
    var cashier = await CashierRequest.getLast();

    final lastDate = cashier.date;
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

    SaleRequest.storeCredit(carts, data, cashier);
  }

  Future<void> storeExpense(Transaction transaction) async {
    //get last cash register
    var cashier = await CashierRequest.getLast();

    final nowDate = Convert.dateTimeToDate(DateTime.now());
    final lastDate = Convert.dateTimeToDate(cashier.date);

    // if now date is recent than last register date, we add a new one
    if (nowDate.isAfter(lastDate)) {
      var tabNumber = cashier.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      cashier = Cashier(
        id: 0,
        number: number,
        date: nowDate,
        amount: 0,
        expense: 0,
      );

      final id = await CashierRequest.store(cashier);
      cashier = await CashierRequest.getOne(id);
    }

    final transactionId = await TransactionRequest.store(
      transaction.copyWith(
        date: Convert.dateTimeToDate(DateTime.now()),
        cashierId: cashier.id,
      ),
    );

    // updating cash register
    CashierRequest.update(
      cashier.copyWith(
        amount: (cashier.amount - transaction.net),
        expense: (cashier.expense + transaction.net),
      ),
    );

    PaymentRequest.store(
      Payment(
        id: 0,
        transactionId: transactionId,
        cashierId: cashier.id,
        amount: transaction.net,
        type: "espèce",
        date: transaction.date,
      ),
    );
  }
}
