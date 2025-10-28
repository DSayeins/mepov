import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/sale/cart/domain/repository/cart_repo.dart';

class CartGetAllByPayment {
  final CartRepo _repo;

  CartGetAllByPayment(repo) : _repo = repo;

  Future<List<Cart>> call(int paymentID) async {
    return await _repo.getAllByPayment(paymentID);
  }
}
