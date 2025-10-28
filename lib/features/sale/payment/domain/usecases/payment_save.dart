import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/sale/payment/domain/repository/payment_repo.dart';

class PaymentSave {
  final PaymentRepo _repo;

  PaymentSave(repo) : _repo = repo;

  Future<void> call(List<Cart> carts) async {
    return await _repo.store(carts);
  }
}
