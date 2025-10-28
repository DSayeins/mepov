import 'package:mepov/cores/models/cart.dart';

abstract class CartRepo {
  Future<List<Cart>> getAllByPayment(int paymentID);

  Future<List<Cart>> getAll();

  Future<int> getProductCount(int cashRegisterId);
}
