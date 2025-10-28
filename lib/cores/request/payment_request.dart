import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/config/request/request.dart';

class PaymentRequest {
  final _request = Request('payments');

  Future<void> store(Payment payment) async {
    await _request.store(
      columns: [
        'cash_register_id=:cash_register_id',
        'amount=:amount',
        'date=:date'
      ],
      params: payment.toMap(),
    );
  }

  Future<Payment> getlast() async {
    final map = await _request.getOne(
      orderBy: 'id desc',
    );

    return Payment.fromMap(map!);
  }

  Future<List<Payment>> getAllByCashRegister(int cashRegisterID) async {
    final list = await _request.getAll(
      conditions: 'cash_register_id=:id ',
      orderBy: 'date',
      params: {'id': cashRegisterID},
    );

    return list.map((map) => Payment.fromMap(map)).toList();
  }

  Future<List<BestSeller>> getBestSellers() async {
    final list = await _request.getAll(
      columns: [
        'products.name',
        'products.description',
        'sum(carts.quantity) as quantity',
      ],
      innerJoins: [
        'inner join products on carts.product_id=products.id',
        'inner join payments on carts.payment_id=payments.id',
        'inner join cash_registers on payments.cash_register_id=cash_registers.id',
      ],
      groupBy: 'products.name',
    );

    return list.map((map) => BestSeller.fromMap(map)).toList();
  }
}
