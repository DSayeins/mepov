import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/refund_item.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/request/movement_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/refund_item_request.dart';
import 'package:mepov/cores/request/refund_request.dart';
import 'package:mepov/cores/request/transaction_item_request.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

class SaleController {
  Future<void> storeSale(List<CartData> carts, Map<String, dynamic> data) async {
    int amount = data['amount']!;
    int net = data['net']!;
    int discount = data['discount']!;
    String transactionType = data['transactionType'];
    String paymentMethod = data['paymentMethod'];

    //get last cash register
    var cashier = await _getCashier();

    // updating cash register
    await CashierRequest.update(cashier.copyWith(payment: (cashier.payment + net), total: cashier.total + net));

    // store payment
    final saleId = await SaleRequest.store(
      Sale(
        id: 0,
        brut: amount,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
        status: 'payer',
        remain: 0,
      ),
    );

    await PaymentRequest.store(
      Payment(
        id: 0,
        saleId: saleId,
        cashierId: cashier.id,
        amount: amount,
        date: DateTime.now(),
        method: paymentMethod,
      ),
    );

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      final product = await ProductRequest.getById(cart.productId);
      final movement = Movement(
        id: 0,
        productId: cart.productId,
        quantity: -cart.quantity,
        origin: 'boutique',
        destination: 'client',
        type: 'sortie',
        description: 'vente',
        date: DateTime.now(),
      );

      await ProductRequest.update(product.copyWith(quantity: product.quantity - cart.quantity));

      await MovementRequest.store(movement);

      await SaleItemRequest.store(SaleItem(id: 0, productId: cart.productId, saleId: saleId, quantity: cart.quantity));
    }
  }

  Future<void> storeCredit(List<CartData> carts, Map<String, dynamic> data) async {
    int brut = data['brut']!;
    int net = data['net']!;
    int discount = data['discount']!;
    int customerId = data['customerId']!;
    String transactionType = data['transactionType'];

    // store payment
    final saleId = await SaleRequest.store(
      Sale(
        id: 0,
        customerId: customerId,
        brut: brut,
        date: DateTime.now(),
        discount: discount,
        net: net,
        type: transactionType,
        status: 'encours',
        remain: net,
      ),
    );

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      final product = await ProductRequest.getById(cart.productId);
      final movement = Movement(
        id: 0,
        productId: cart.productId,
        quantity: -cart.quantity,
        origin: 'boutique',
        destination: 'client',
        type: 'sortie',
        description: 'crédit',
        date: DateTime.now(),
      );

      await ProductRequest.update(product.copyWith(quantity: product.quantity - cart.quantity));

      await MovementRequest.store(movement);

      await SaleItemRequest.store(SaleItem(id: 0, productId: cart.productId, saleId: saleId, quantity: cart.quantity));
    }
  }

  Future<void> storeRefund(List<CartData> carts, Map<String, dynamic> data) async {
    final int brut = data['brut']!;
    final int net = data['net']!;
    final int discount = data['discount']!;
    final String description = data['description'];

    final cashier = await _getCashier();
    await CashierRequest.update(cashier.copyWith(total: (cashier.total - net), refund: (cashier.refund + net)));

    // store refund
    final refundId = await RefundRequest.store(
      Refund(
        id: 0,
        brut: brut,
        date: DateTime.now(),
        discount: discount,
        net: net,
        cashierId: cashier.id,
        description: description,
      ),
    );

    // updating stocks quantity and adding an action to history
    for (var cart in carts) {
      final product = await ProductRequest.getById(cart.productId);

      final movement = Movement(
        id: 0,
        productId: cart.productId,
        quantity: cart.quantity,
        origin: 'client',
        destination: 'boutique',
        type: 'entrée',
        description: 'remboursement',
        date: DateTime.now(),
      );

      await ProductRequest.update(product.copyWith(quantity: product.quantity + cart.quantity));

      await MovementRequest.store(movement);

      await RefundItemRequest.store(
        RefundItem(id: 0, productId: cart.productId, quantity: cart.quantity, refundId: refundId),
      );
    }
  }

  Future<Cashier> _getCashier() async {
    var cashier = await CashierRequest.getLast();

    final lastDate = Convert.dateTimeToDate(cashier.date);
    final nowDate = Convert.dateTimeToDate(DateTime.now());

    // if now date is recent than last register date, we add a new one
    if (nowDate.isAfter(lastDate)) {
      var tabNumber = cashier.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      cashier = Cashier(id: 0, number: number, date: DateTime.now(), payment: 0, expense: 0, refund: 0, total: 0);

      final id = await CashierRequest.store(cashier);
      cashier = await CashierRequest.getOne(id);
    }

    return cashier;
  }
}
