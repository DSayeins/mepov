import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/spent_request.dart';

class CashierController {
  final cashRegisterRequest = CashierRequest();
  final spentRequest = SpentRequest();

  Future<List<Cashier>> getAll() async {
    return await cashRegisterRequest.getAll();
  }

  Future<void> store() async {
    var lastRegister = await cashRegisterRequest.getLast();

    late Cashier register;

    if (lastRegister != null) {
      var tabNumber = lastRegister.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      register = Cashier(
        id: 0,
        number: number,
        date: DateTime.now(),
        amount: 0,
        spent: 0,
      );
    } else {
      register = Cashier(
        id: 0,
        number: 'CSH-1',
        date: DateTime.now(),
        amount: 0,
        spent: 0,
      );
    }

    await cashRegisterRequest.store(register);
  }

  Future<Cashier> getLast() async {
    final register = await cashRegisterRequest.getLast();

    if (register == null) {
      throw CustomException(message: "Veuillez créer une caisse.");
    }

    return register;
  }

  Future<List<DetailDataToExport>> getAllData(
      DateTime? start, DateTime? end) async {
    final list = await cashRegisterRequest.getAllDetail(start, end);
    return list;
  }

  Future<List<Expense>> getSpendsByCashier(int cashRegisterId) async {
    final spends = await spentRequest.getAllByCashier(cashRegisterId);

    return spends;
  }

  Future<List<Payment>> getPayments(int cashRegisterId) async {
    final request = PaymentRequest();
    return await request.getAllByCashier(cashRegisterId);
  }
}
