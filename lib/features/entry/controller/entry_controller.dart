import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/request/entry_request.dart';
import 'package:mepov/cores/request/product_request.dart';

class EntryController {
  Future<void> delete(int id) async {
    await EntryRequest.delete(id);
  }

  Future<List<Entry>> getAllByProduct(int productId) async {
    return await EntryRequest.getAllByProduct(productId);
  }

  Future<void> store(Entry entry) async {
    final product = await ProductRequest.getById(entry.productId);

    await ProductRequest.update(
      product.copyWith(quantity: product.quantity + entry.quantity),
    );

    await EntryRequest.store(entry);
  }
}
