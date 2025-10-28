import 'package:mepov/features/products/domain/repository/product_repository.dart';

class ProductDelete {
  final ProductRepository _repo;

  ProductDelete(this._repo);

  Future<void> call(int id) async {
    await _repo.delete(id);
  }
}
