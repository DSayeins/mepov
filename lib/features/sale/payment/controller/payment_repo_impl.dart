import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/cores/request/cart_request.dart';
import 'package:mepov/cores/request/cash_register_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/stock_history_request.dart';
import 'package:mepov/cores/request/stock_request.dart';
import 'package:mepov/features/sale/payment/domain/repository/payment_repo.dart';

class PaymentRepoImpl extends PaymentRepo {
  final pRequest = PaymentRequest();
  final cashRegisterRequest = CashRegisterRequest();
  final stockRequest = StockRequest();
  final stockHistoryRequest = StockHistoryRequest();
  final cartRequest = CartRequest();

  @override
  Future<void> store(List<Cart> carts) async {
    int amount = 0;

    //get last cash register
    var register = await cashRegisterRequest.getLast();

    // if register is null we create a new one
    if (register == null) {
      await cashRegisterRequest.store(CashRegister(
        number: 'CASH-1',
        amount: 0,
        spent: 0,
        date: DateTime.now(),
        id: null,
      ));

      register = await cashRegisterRequest.getLast();
    }

    final lastDate = register!.date;
    final nowDate = DateTime.now();

    // if now date is recent than last register date, we add a new one
    if (DateTime(nowDate.year, nowDate.month, nowDate.day)
        .isAfter(DateTime(lastDate.year, lastDate.month, lastDate.day))) {
      var tabNumber = register.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      register = CashRegister(
        id: 0,
        number: number,
        date: DateTime.now(),
        amount: 0,
        spent: 0,
      );

      await cashRegisterRequest.store(register);

      register = await cashRegisterRequest.getLast();
    }

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      amount += cart.total;

      var stock = await stockRequest.getByProduct(cart.productId);

      await stockRequest.update(
        stock.copyWith(
          quantity: (stock.quantity - cart.quantity),
        ),
      );

      await stockHistoryRequest.store(
        StockHistory(
          id: 0,
          stockId: stock.id,
          quantity: cart.quantity,
          title: "Sortie",
          date: DateTime.now(),
        ),
      );
    }

    // updating cash register
    cashRegisterRequest.update(
      register!.copyWith(
        amount: (register.amount + amount),
      ),
    );

    // store payment
    await pRequest.store(
      Payment(
        null,
        register.id!,
        amount,
        DateTime.now(),
      ),
    );

    final lastPayment = await pRequest.getlast();

    // code to add list of cart
    for (final cart in carts) {
      await cartRequest.store(
        cart.copyWith(
          paymentId: lastPayment.id,
        ),
      );
    }
  }

  @override
  Future<List<Payment>> getAllByCashRegister(int cashRegisterId) async {
    return await pRequest.getAllByCashRegister(cashRegisterId);
  }

  @override
  Future<List<BestSeller>> getBetSellers() async {
    return pRequest.getBestSellers();
  }
}
