import 'package:mepov/cores/models/sale_product.dart';
import 'package:mepov/cores/request/sale_product_request.dart';

class SaleProductController {
  Future<List<SaleProduct>> getAll() async {
    return await SaleProductRequest.getAll();
  }
}
