import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';

class CashierController {
  final cashRegisterRequest = CashierRequest();
  final spentRequest = ExpenseRequest();

  Future<List<Cashier>> getAll() async {
    return await CashierRequest.getAll();
  }

  Future<void> store() async {
    var lastRegister = await CashierRequest.getLast();

    late Cashier register;

    var tabNumber = lastRegister.number.split('-');
    var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

    register = Cashier(id: 0, number: number, date: DateTime.now(), amount: 0, expense: 0);

    await CashierRequest.store(register);
  }

  Future<Cashier> getLast() async {
    final register = await CashierRequest.getLast();
    return register;
  }

  Future<List<DetailDataToExport>> getAllData(DateTime? start, DateTime? end) async {
    return await CashierRequest.getAllDetail(start, end);
  }

  Future<List<Expense>> getExpenseByCashier(int cashRegisterId) async {
    return await ExpenseRequest.getAllByCashier(cashRegisterId);
  }

  Future<List<Transaction>> getPayments(int cashRegisterId) async {
    // final request = TransactionRequest();
    // return await ExpenseRequest.getAllByCashier(cashRegisterId);
    throw UnimplementedError();
  }
}
