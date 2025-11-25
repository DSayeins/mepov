import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/dashboard_request.dart';
import 'package:mepov/cores/request/product_request.dart';

class DashboardController {
  Future<Cashier> getCashier() async {
    return await CashierRequest.getLast();
  }

  Future<List<Product>> getOutofstock() async {
    return await ProductRequest.getOutofstock();
  }

  Future<List<Sale>> getLastSale() async {
    return await DashboardRequest.getAll();
  }
}
