import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/expense.dart';

abstract class CashRegisterRepo {
  Future<List<Cashier>> getAll();

  Future<void> store();

  Future<Cashier?> getLast();

  Future<List<DetailDataToExport>> getAllData(DateTime? start, DateTime? end);

  Future<List<Expense>> getSpendsByCashRegister(int cashRegisterId);

  Future<List<Payment>> getPayments(int cashRegisterId);
}
