import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/product.dart';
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

    final date = Convert.dateTimeToDate(DateTime.now());
    await EntryRequest.store(entry.copyWith(date: date));
  }

  Future<Product> getProduct(int productId) async {
    return await ProductRequest.getById(productId);
  }
}
