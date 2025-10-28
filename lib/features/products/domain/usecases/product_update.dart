import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/domain/repository/product_repository.dart';

class ProductUpdate {
  final ProductRepository _repo;

  ProductUpdate(this._repo);

  Future<void> call(Product product) async {
    await _repo.update(product);
  }
}
