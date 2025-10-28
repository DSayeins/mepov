import 'package:mepov/features/sale/cart/domain/repository/cart_repo.dart';

class GetProductCount {
  final CartRepo _repo;

  GetProductCount(repo) : _repo = repo;

  Future<int> call(int cashRegisterId) async {
    return _repo.getProductCount(cashRegisterId);
  }
}
