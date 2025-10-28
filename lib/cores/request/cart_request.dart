import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/config/request/request.dart';

class CartRequest {
  final _request = Request('carts');

  Future<void> store(Cart cart) async {
    await _request.store(
      columns: [
        'product_id=:product_id',
        'quantity=:quantity',
        'unit_amount=:unit_amount',
        'discount=:discount',
        'total=:total',
        'payment_id=:payment_id',
      ],
      params: cart.toMap(),
    );
  }

  Future<List<Cart>> getAllByPayment(int paymentID) async {
    final list = await _request.getAll(
      columns: [
        'carts.*',
        'products.name',
      ],
      innerJoins: ['inner join products on carts.product_id=products.id'],
      conditions: 'payment_id=:id',
      params: {'id': paymentID},
    );

    return list.map((e) => Cart.fromMap(e)).toList();
  }

  Future<int> getProductCount(int cashRegisterId) async {
    final map = await _request.getOne(
      columns: ['sum(carts.quantity) as total'],
      innerJoins: ['inner join payments on carts.payment_id=payments.id'],
      conditions: 'cash_register_id=:id',
      params: {'id': cashRegisterId},
    );

    if (map == null) return 0;

    return int.parse(map['total']);
  }
}
