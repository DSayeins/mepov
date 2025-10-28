import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/domain/repository/product_repository.dart';

class ProductGetAll {
  final ProductRepository _repo;

  ProductGetAll(this._repo);

  Future<List<Product>> call() async {
    return await _repo.getAll();
  }
}
