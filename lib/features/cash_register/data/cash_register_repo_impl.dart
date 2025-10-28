import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/cores/request/cash_register_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/spent_request.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterRepoImpl extends CashRegisterRepo {
  final cashRegisterRequest = CashRegisterRequest();
  final spentRequest = SpentRequest();

  @override
  Future<List<CashRegister>> getAll() async {
    return await cashRegisterRequest.getAll();
  }

  @override
  Future<void> store() async {
    var lastRegister = await cashRegisterRequest.getLast();

    late CashRegister register;

    if (lastRegister != null) {
      var tabNumber = lastRegister.number.split('-');
      var number = "${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}";

      register = CashRegister(
        id: 0,
        number: number,
        date: DateTime.now(),
        amount: 0,
        spent: 0,
      );
    } else {
      register = CashRegister(
        id: 0,
        number: 'falabi-1',
        date: DateTime.now(),
        amount: 0,
        spent: 0,
      );
    }

    await cashRegisterRequest.store(register);
  }

  @override
  Future<CashRegister> getLast() async {
    final register = await cashRegisterRequest.getLast();

    if (register == null) {
      throw CustomException(message: "Veuillez créer une caisse.");
    }

    return register;
  }

  @override
  Future<List<DetailDataToExport>> getAllData(DateTime? start, DateTime? end) async {
    final list = await cashRegisterRequest.getAllDetail(start, end);
    return list;
  }

  @override
  Future<List<Spent>> getSpendsByCashRegister(int cashRegisterId) async {
    final spends = await spentRequest.getAllByCashRegister(cashRegisterId);

    return spends;
  }

  @override
  Future<List<Payment>> getPayments(int cashRegisterId) async {
    final request = PaymentRequest();
    return await request.getAllByCashRegister(cashRegisterId);
  }
}
