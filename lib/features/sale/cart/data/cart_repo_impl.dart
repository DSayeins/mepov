import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/request/cart_request.dart';
import 'package:mepov/features/sale/cart/domain/repository/cart_repo.dart';

class CartRepoImpl extends CartRepo {
  final cartRequest = CartRequest();

  @override
  Future<List<Cart>> getAll() {
    // TODO: implement getAll
    throw UnimplementedError();
  }

  @override
  Future<List<Cart>> getAllByPayment(int paymentID) async {
    return await cartRequest.getAllByPayment(paymentID);
  }

  @override
  Future<int> getProductCount(int cashRegisterId) async {
    return cartRequest.getProductCount(cashRegisterId);
  }
}
