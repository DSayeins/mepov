import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/request/cart_request.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/exist_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/stock_request.dart';

class PaymentController {
  Future<void> store(List<CartData> carts, Map<String, dynamic> data) async {
    int amount = data['amount']!;
    int net = data['net']!;
    int discount = data['discount']!;
    String type = data['type'];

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
          type: "vente",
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
    final paymentId = await PaymentRequest.store(
      Payment(
        id: 0,
        cashierId: cashier.id,
        brut: amount,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: type,
      ),
    );

    // code to add list of cart
    for (final cart in carts) {
      await CartRequest.store(
        Cart(
          id: 0,
          productId: cart.productId,
          paymentId: paymentId,
          quantity: cart.quantity,
        ),
      );
    }
  }

  Future<List<Payment>> getAllByCashRegister(int cashRegisterId) async {
    return await PaymentRequest.getAllByCashRegister(cashRegisterId);
  }

  Future<List<BestSeller>> getBetSellers() async {
    return PaymentRequest.getBestSellers();
  }
}
