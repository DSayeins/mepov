import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/payment.dart';

abstract class PaymentRepo {
  Future<void> store(List<Cart> carts);

  Future<List<Payment>> getAllByCashRegister(int cashRegisterId);

  Future<List<BestSeller>> getBetSellers();
}
