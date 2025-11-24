import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/refund_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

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

    register = Cashier(id: 0, number: number, date: DateTime.now(), payment: 0, expense: 0, refund: 0, total: 0);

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

  Future<List<Sale>> getSales(int cashierId) async {
    // final request = TransactionRequest();
    // return await ExpenseRequest.getAllByCashier(cashRegisterId);
    throw UnimplementedError();
  }

  Future<void> exportExcel(List<Cashier> cashiers) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des caisses.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Caisses'];

    excel.delete("Sheet1");

    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Numéro'),
      TextCellValue('Montant'),
      TextCellValue('Dépense'),
      TextCellValue('Remboursement'),
      TextCellValue("Date"),
    ]);

    int cpt = 1;

    for (var cashier in cashiers) {
      sheet.appendRow([
        IntCellValue(cpt),
        TextCellValue(cashier.number),
        IntCellValue(cashier.payment),
        IntCellValue(cashier.expense),
        IntCellValue(cashier.refund),
        DateCellValue.fromDateTime(cashier.date),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }

  Future<void> expenseExportExcel(Cashier cashier, List<Expense> expenses) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des dépenses de la caisse ${cashier.number}.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Liste des dépenses'];

    excel.delete("Sheet1");

    sheet.appendRow([TextCellValue('Numéro'), TextCellValue(cashier.number)]);

    sheet.appendRow([TextCellValue('Montant'), IntCellValue(cashier.payment)]);

    sheet.appendRow([TextCellValue('Dépense'), IntCellValue(cashier.expense)]);

    sheet.appendRow([TextCellValue('Remboursement'), IntCellValue(cashier.refund)]);

    sheet.appendRow([TextCellValue('Total'), IntCellValue(cashier.total)]);

    sheet.appendRow([TextCellValue('Date'), DateCellValue.fromDateTime(cashier.date)]);

    sheet.appendRow([TextCellValue(''), TextCellValue('Description'), TextCellValue('Montant')]);

    int cpt = 1;

    for (var expense in expenses) {
      sheet.appendRow([IntCellValue(cpt), TextCellValue(expense.description), IntCellValue(expense.amount)]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }

  Future<void> refundExportExcel(Cashier cashier, List<Refund> refunds) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des remboursements de la caisse ${cashier.number}.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Liste des remboursements'];

    excel.delete("Sheet1");

    sheet.appendRow([TextCellValue('Numéro'), TextCellValue(cashier.number)]);

    sheet.appendRow([TextCellValue('Montant'), IntCellValue(cashier.payment)]);

    sheet.appendRow([TextCellValue('Dépense'), IntCellValue(cashier.expense)]);

    sheet.appendRow([TextCellValue('Remboursement'), IntCellValue(cashier.refund)]);

    sheet.appendRow([TextCellValue('Total'), IntCellValue(cashier.total)]);

    sheet.appendRow([TextCellValue('Date'), DateCellValue.fromDateTime(cashier.date)]);

    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Montant brut'),
      TextCellValue('Réduction'),
      TextCellValue('Montant net'),
    ]);

    int cpt = 1;

    for (var refund in refunds) {
      sheet.appendRow([
        IntCellValue(cpt),
        IntCellValue(refund.brut),
        IntCellValue(refund.discount),
        IntCellValue(refund.net),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }

  Future<void> saleExportExcel(Cashier cashier, List<Sale> sales) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des ventes de la caisse ${cashier.number}.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Liste des ventes'];

    excel.delete("Sheet1");

    sheet.appendRow([TextCellValue('Numéro'), TextCellValue(cashier.number)]);

    sheet.appendRow([TextCellValue('Paiement'), IntCellValue(cashier.payment)]);

    sheet.appendRow([TextCellValue('Dépense'), IntCellValue(cashier.expense)]);

    sheet.appendRow([TextCellValue('Remboursement'), IntCellValue(cashier.refund)]);

    sheet.appendRow([TextCellValue('Total'), IntCellValue(cashier.total)]);

    sheet.appendRow([TextCellValue('Date'), DateCellValue.fromDateTime(cashier.date)]);

    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Type'),
      TextCellValue('Montant brut'),
      TextCellValue('Réduction'),
      TextCellValue('Montant net'),
      TextCellValue('Statut'),
    ]);

    int cpt = 1;

    for (var sale in sales) {
      sheet.appendRow([
        IntCellValue(cpt),
        TextCellValue(sale.type),
        IntCellValue(sale.brut),
        IntCellValue(sale.discount),
        IntCellValue(sale.net),
        TextCellValue(sale.status),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }

  Future<void> paymentExportExcel(Cashier cashier, List<Payment> payments) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des ventes de la caisse ${cashier.number}.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Liste des ventes'];

    excel.delete("Sheet1");

    sheet.appendRow([TextCellValue('Numéro'), TextCellValue(cashier.number)]);

    sheet.appendRow([TextCellValue('Paiement'), IntCellValue(cashier.payment)]);

    sheet.appendRow([TextCellValue('Dépense'), IntCellValue(cashier.expense)]);

    sheet.appendRow([TextCellValue('Remboursement'), IntCellValue(cashier.refund)]);

    sheet.appendRow([TextCellValue('Total'), IntCellValue(cashier.total)]);

    sheet.appendRow([TextCellValue('Date'), DateCellValue.fromDateTime(cashier.date)]);

    sheet.appendRow([TextCellValue(''), TextCellValue('Methode'), TextCellValue('Montant ')]);

    int cpt = 1;

    for (var payment in payments) {
      sheet.appendRow([IntCellValue(cpt), TextCellValue(payment.method), IntCellValue(payment.amount)]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }

  Future<List<Expense>> getExpenses(int cashierId) async {
    return await ExpenseRequest.getAllByCashier(cashierId);
  }

  Future<List<Refund>> getRefunds(int cashierId) async {
    return await RefundRequest.getAllByCashier(cashierId);
  }

  Future<List<Payment>> getPayments(int cashierId) async {
    return await PaymentRequest.getAllByCashier(cashierId);
  }
}
