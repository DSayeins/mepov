import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/exist_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/stock_request.dart';

class PaymentController {
  Future<void> store(List<Cart> carts) async {
    int amount = 0;

    //get last cash register
    var cashier = await CashierRequest.getLast();

    // if register is null we create a new one
    if (cashier == null) {
      await CashierRequest.store(Cashier(
        number: 'CASH-1',
        amount: 0,
        spent: 0,
        date: DateTime.now(),
        id: 0,
      ));

      cashier = await CashierRequest.getLast();
    }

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
        spent: 0,
      );

      await CashierRequest.store(cashier);

      cashier = await CashierRequest.getLast();
    }

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      amount += cart.total;

      var stock = await StockRequest.getByProduct(cart.productId);

      if (stock != null) {
        // await StockRequest.retrieve(
        //   stock.copyWith(
        //     quantity: (stock.quantity - cart.quantity),
        //   ),
        // );

        await ExitRequest.store(
          Exit(
            id: 0,
            stockId: stock.id,
            quantity: cart.quantity,
            type: "Sortie",
            date: DateTime.now(),
            destination: 'client',
          ),
        );
      }
    }

    // updating cash register
    CashierRequest.update(
      cashier!.copyWith(
        amount: (cashier.amount + amount),
      ),
    );

    // store payment
    await PaymentRequest.store(
      Payment(
        id: 0,
        cashierId: cashier.id,
        brut: amount,
        date: DateTime.now(),
        discount: 0,
        net: amount,
      ),
    );

    // final lastPayment = await PaymentRequest.getlast();

    // code to add list of cart
    // for (final cart in carts) {
    //   await cartRequest.store(
    //     cart.copyWith(
    //       paymentId: lastPayment.id,
    //     ),
    //   );
    // }
  }

  Future<List<Payment>> getAllByCashRegister(int cashRegisterId) async {
    return await PaymentRequest.getAllByCashRegister(cashRegisterId);
  }

  Future<List<BestSeller>> getBetSellers() async {
    return PaymentRequest.getBestSellers();
  }
}
