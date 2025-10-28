import 'package:mepov/cores/models/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getAll();

  Future<void> update(Product product);

  Future<void> store(Product product);

  Future<void> delete(int id);
}
