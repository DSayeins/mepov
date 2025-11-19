import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/exist_request.dart';
import 'package:mepov/cores/request/product_request.dart';

class ExitController {
  Future<void> delete(int id) async {
    await ExitRequest.delete(id);
  }

  Future<List<Exit>> getAllByStock(int stockId) async {
    return await ExitRequest.getAllByStock(stockId);
  }

  Future<void> store(Exit exit) async {
    final product = await ProductRequest.getById(exit.productId);
    await ProductRequest.update(product.copyWith(quantity: product.quantity - exit.quantity));
    await ExitRequest.store(exit);
  }

  Future<Product> getProduct(int productId) async {
    return await ProductRequest.getById(productId);
  }
}
