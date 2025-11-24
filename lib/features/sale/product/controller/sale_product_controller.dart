import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/sale_product_request.dart';

class SaleProductController {
  Future<List<Product>> getAll() async {
    return await SaleProductRequest.getAll();
  }
}
