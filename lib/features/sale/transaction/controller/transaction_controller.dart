import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/request/customer_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

class TransactionController {
  Future<List<Sale>> getAllByCashRegister(int cashRegisterId) async {
    return await SaleRequest.getAllByCashier(cashRegisterId);
  }

  Future<List<BestSeller>> getBetSellers() async {
    return SaleRequest.getBestSellers();
  }

  Future<List<Customer>> getCustomers() async {
    return await CustomerRequest.getAll();
  }
}
