import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/cores/request/customer_request.dart';
import 'package:mepov/cores/request/transaction_request.dart';

class TransactionController {
  Future<List<Transaction>> getAllByCashRegister(int cashRegisterId) async {
    return await TransactionRequest.getAllByCashRegister(cashRegisterId);
  }

  Future<List<BestSeller>> getBetSellers() async {
    return TransactionRequest.getBestSellers();
  }

  Future<List<Customer>> getCustomers() async {
    return await CustomerRequest.getAll();
  }
}
