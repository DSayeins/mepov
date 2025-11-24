import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/credit_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class CreditController {
  Future<List<CreditData>> getCredits() async {
    return await CreditRequest.getAll();
  }

  Future<List<Payment>> getPayments(int creditId) async {
    return await PaymentRequest.getAllBySale(creditId);
  }

  Future<CreditData> getCredit(int id) async {
    return await CreditRequest.getOne(id);
  }

  Future<void> storePayment(Map<String, dynamic> data) async {
    final payment = Payment.fromMap(data);
    final cashier = await CashierRequest.getLast();
    final date = DateTime.now();
    final sale = await SaleRequest.getOne(payment.saleId);

    final remain = sale.remain - payment.amount;

    await PaymentRequest.store(payment.copyWith(date: date, cashierId: cashier.id));
    await CashierRequest.update(
      cashier.copyWith(payment: cashier.payment + payment.amount, total: cashier.total + payment.amount),
    );

    if (remain <= 0) {
      await SaleRequest.update(sale.copyWith(status: 'payer', remain: remain));
    } else {
      await SaleRequest.update(sale.copyWith(remain: remain));
    }
  }

  Future<void> exportExcel(List<CreditData> credits) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des crédits.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Liste des ventes'];

    excel.delete("Sheet1");

    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Nom'),
      TextCellValue('Prénom'),
      TextCellValue('Téléphone'),
      TextCellValue('Montant brut'),
      TextCellValue('Réduction'),
      TextCellValue('Montant net'),
      TextCellValue('Montant restant'),
      TextCellValue('Statut'),
    ]);

    int cpt = 1;

    for (var credit in credits) {
      sheet.appendRow([
        IntCellValue(cpt),
        TextCellValue(credit.firstname),
        TextCellValue(credit.lastname),
        TextCellValue(credit.phone),
        IntCellValue(credit.brut),
        IntCellValue(credit.discount),
        IntCellValue(credit.net),
        IntCellValue(credit.remain),
        TextCellValue(credit.status),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }

  Future<void> paymentExportExcel(CreditData credit, List<Payment> payments) async {
    var documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());

    final filename = "$date liste des paiements de crédit.xlsx";

    final documentPath = documentDirectory.path;
    var filePath = path.join(documentPath, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Liste des ventes'];

    excel.delete("Sheet1");

    sheet.appendRow([TextCellValue("Nom complet"), TextCellValue(credit.fullname)]);
    sheet.appendRow([TextCellValue("Téléphone"), TextCellValue(credit.phone)]);
    sheet.appendRow([TextCellValue("Montant brut"), IntCellValue(credit.brut)]);
    sheet.appendRow([TextCellValue("Réduction"), IntCellValue(credit.discount)]);
    sheet.appendRow([TextCellValue("Montant net"), IntCellValue(credit.net)]);
    sheet.appendRow([TextCellValue("Montant restant"), IntCellValue(credit.remain)]);
    sheet.appendRow([TextCellValue("Statut"), TextCellValue(credit.status)]);

    sheet.appendRow([TextCellValue(''), TextCellValue('Methode'), TextCellValue('Montant'), TextCellValue('Date')]);

    int cpt = 1;

    for (var payment in payments) {
      sheet.appendRow([
        IntCellValue(cpt),
        TextCellValue(payment.method),
        IntCellValue(payment.amount),
        DateCellValue.fromDateTime(payment.date),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }
}
