import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/spent.dart';

abstract class CashRegisterRepo {
  Future<List<CashRegister>> getAll();

  Future<void> store();

  Future<CashRegister?> getLast();

  Future<List<DetailDataToExport>> getAllData(DateTime? start, DateTime? end);

  Future<List<Spent>> getSpendsByCashRegister(int cashRegisterId);

  Future<List<Payment>> getPayments(int cashRegisterId);
}
