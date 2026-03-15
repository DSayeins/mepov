import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_sumary.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/refund_request.dart';
import 'package:mepov/cores/request/sale_item_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// ─────────────────────────────────────────────
//  CASHIER CONTROLLER
//  Gestion des caisses et exports Excel
// ─────────────────────────────────────────────

class CashierController {
  final _cashierRequest = CashierRequest();

  // ───────────────────────────────────────────
  //  CAISSE - CRUD
  // ───────────────────────────────────────────

  /// Retourne toutes les caisses
  Future<List<Cashier>> getAll() async {
    return await _cashierRequest.getAll();
  }

  /// Retourne la dernière caisse
  Future<Cashier?> getLast() async {
    return await _cashierRequest.getLast();
  }

  /// Crée une nouvelle caisse avec numéro incrémenté
  Future<void> store() async {
    final last = await _cashierRequest.getLast();
    if (last == null) {
      throw Exception('Aucune caisse trouvée. Veuillez initialiser la première caisse.');
    }

    final nextNumber = _incrementCashierNumber(last.number);
    final newCashier = Cashier(
      id: 0,
      number: nextNumber,
      date: DateTime.now(),
      payment: 0,
      expense: 0,
      refund: 0,
      total: 0,
    );

    await _cashierRequest.store(newCashier.toMap());
  }

  /// Enregistre le fond d'ouverture de la caisse
  Future<void> setOpeningBalance(int cashierId, int amount) async {
    await _cashierRequest.setOpeningBalance(cashierId, amount);
  }

  /// Clôture la caisse avec le comptage physique
  Future<void> closeCashier(int cashierId, int physicalCount) async {
    await _cashierRequest.closeCashier(cashierId, physicalCount);
  }

  /// Filtre les caisses par période
  Future<List<Cashier>> filter(DateTime start, DateTime end) async {
    return await _cashierRequest.filterByDate(start, end);
  }

  // ───────────────────────────────────────────
  //  DONNÉES CAISSE
  // ───────────────────────────────────────────

  /// Retourne les données détaillées pour export
  Future<List<DetailDataToExport>> getAllData(DateTime? start, DateTime? end) async {
    return await _cashierRequest.getAllDetail(start: start, end: end);
  }

  /// Retourne les dépenses d'une caisse
  Future<List<Expense>> getExpenses(int cashierId) async {
    final request = ExpenseRequest();
    return await request.getByCashier(cashierId);
  }

  /// Retourne les remboursements d'une caisse
  Future<List<Refund>> getRefunds(int cashierId) async {
    final request = RefundRequest();
    return await request.getByCashier(cashierId);
  }

  /// Retourne les paiements d'une caisse
  Future<List<Payment>> getPayments(int cashierId) async {
    final request = PaymentRequest();
    return await request.getByCashier(cashierId);
  }

  /// Retourne le résumé des paiements par méthode
  Future<List<PaymentSummary>> getPaymentSummary(int cashierId) async {
    final request = PaymentRequest();
    return await request.getPaymentSummary(cashierId);
  }

  /// Retourne une vente par son ID
  Future<Sale> getSaleById(int saleId) async {
    final request = SaleRequest();
    return await request.getOne(saleId);
  }

  /// Retourne les items d'une vente
  Future<List<SaleItem>> getSaleItemsBySale(int saleId) async {
    final request = SaleItemRequest();
    return await request.getBySale(saleId);
  }

  // ───────────────────────────────────────────
  //  EXPORTS EXCEL
  // ───────────────────────────────────────────

  /// Exporte la liste des caisses
  Future<String> exportCashiersList(List<Cashier> cashiers) async {
    final filePath = await _makePath('Liste des caisses.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Caisses'];
    excel.delete('Sheet1');

    // En-têtes
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Numéro'),
      TextCellValue('Paiement'),
      TextCellValue('Dépense'),
      TextCellValue('Remboursement'),
      TextCellValue('Total'),
      TextCellValue('Date'),
    ]);

    // Données
    for (var i = 0; i < cashiers.length; i++) {
      final c = cashiers[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(c.number),
        IntCellValue(c.payment),
        IntCellValue(c.expense),
        IntCellValue(c.refund),
        IntCellValue(c.total),
        DateCellValue.fromDateTime(c.date),
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  /// Exporte les dépenses d'une caisse
  Future<String> exportExpenses(Cashier cashier, List<Expense> expenses) async {
    final filePath = await _makePath('Dépenses caisse ${cashier.number}.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Dépenses'];
    excel.delete('Sheet1');

    // Infos caisse
    _appendCashierInfo(sheet, cashier);

    // En-têtes dépenses
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('N°'),
      TextCellValue('Description'),
      TextCellValue('Montant'),
    ]);

    // Dépenses
    for (var i = 0; i < expenses.length; i++) {
      final e = expenses[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        IntCellValue(e.id),
        TextCellValue(e.description),
        IntCellValue(e.amount),
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  /// Exporte les remboursements d'une caisse
  Future<String> exportRefunds(Cashier cashier, List<Refund> refunds) async {
    final filePath = await _makePath('Remboursements caisse ${cashier.number}.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Remboursements'];
    excel.delete('Sheet1');

    // Infos caisse
    _appendCashierInfo(sheet, cashier);

    // En-têtes remboursements
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('N°'),
      TextCellValue('Brut'),
      TextCellValue('Réduction'),
      TextCellValue('Net'),
    ]);

    // Remboursements
    for (var i = 0; i < refunds.length; i++) {
      final r = refunds[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        IntCellValue(r.id),
        IntCellValue(r.brut),
        IntCellValue(r.discount),
        IntCellValue(r.net),
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  /// Exporte les ventes d'une caisse
  Future<String> exportSales(Cashier cashier, List<Sale> sales) async {
    final filePath = await _makePath('Ventes caisse ${cashier.number}.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Ventes'];
    excel.delete('Sheet1');

    // Infos caisse
    _appendCashierInfo(sheet, cashier);

    // En-têtes ventes
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('N°'),
      TextCellValue('Type'),
      TextCellValue('Brut'),
      TextCellValue('Réduction'),
      TextCellValue('Net'),
      TextCellValue('Statut'),
    ]);

    // Ventes
    for (var i = 0; i < sales.length; i++) {
      final s = sales[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        IntCellValue(s.id),
        TextCellValue(s.type),
        IntCellValue(s.brut),
        IntCellValue(s.discount),
        IntCellValue(s.net),
        TextCellValue(s.status),
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  /// Exporte le résumé des articles vendus sur une période
  Future<String> exportProductSummary(
    List<DetailDataToExport> data, {
    DateTime? start,
    DateTime? end,
  }) async {
    String label = 'Tout';
    if (start != null && end != null) {
      label = '${Convert.dateToStringForDocument(start)} - ${Convert.dateToStringForDocument(end)}';
    }
    final filePath = await _makePath('Rapport articles $label.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Articles'];
    excel.delete('Sheet1');

    // En-têtes
    sheet.appendRow([
      TextCellValue('N°'),
      TextCellValue('Article'),
      TextCellValue('Quantité vendue'),
      TextCellValue('Total généré'),
    ]);

    // Lignes
    for (var i = 0; i < data.length; i++) {
      final d = data[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(d.product),
        IntCellValue(d.quantity),
        IntCellValue(d.amount),
      ]);
    }

    // Totaux
    if (data.isNotEmpty) {
      final totalQty = data.fold(0, (s, d) => s + d.quantity);
      final totalAmt = data.fold(0, (s, d) => s + d.amount);
      sheet.appendRow([]);
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue('TOTAL'),
        IntCellValue(totalQty),
        IntCellValue(totalAmt),
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  /// Exporte les paiements d'une caisse
  Future<String> exportPayments(Cashier cashier, List<Payment> payments) async {
    final filePath = await _makePath('Paiements caisse ${cashier.number}.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Paiements'];
    excel.delete('Sheet1');

    // Infos caisse
    _appendCashierInfo(sheet, cashier);

    // En-têtes paiements
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('N°'),
      TextCellValue('Méthode'),
      TextCellValue('Montant'),
    ]);

    // Paiements
    for (var i = 0; i < payments.length; i++) {
      final p = payments[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        IntCellValue(p.id),
        TextCellValue(p.method),
        IntCellValue(p.amount),
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Incrémente le numéro de caisse (ex: C-001 → C-002)
  String _incrementCashierNumber(String currentNumber) {
    final parts = currentNumber.split('-');
    if (parts.length != 2) {
      throw FormatException('Format de numéro de caisse invalide: $currentNumber');
    }
    final prefix = parts[0];
    final number = int.tryParse(parts[1]) ?? 0;
    return '$prefix-${number + 1}';
  }

  /// Ajoute les infos d'une caisse dans une sheet
  void _appendCashierInfo(Sheet sheet, Cashier cashier) {
    sheet.appendRow([TextCellValue('Numéro'), TextCellValue(cashier.number)]);
    sheet.appendRow([TextCellValue('Paiement'), IntCellValue(cashier.payment)]);
    sheet.appendRow([TextCellValue('Dépense'), IntCellValue(cashier.expense)]);
    sheet.appendRow([TextCellValue('Remboursement'), IntCellValue(cashier.refund)]);
    sheet.appendRow([TextCellValue('Total'), IntCellValue(cashier.total)]);
    sheet.appendRow([TextCellValue('Date'), DateCellValue.fromDateTime(cashier.date)]);
    sheet.appendRow([]); // Ligne vide
  }

  /// Génère le chemin du fichier
  Future<String> _makePath(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    final filename = '$date $name';
    return path.join(directory.path, filename);
  }

  /// Sauvegarde le fichier Excel
  String _saveExcel(Excel excel, String filePath) {
    final bytes = excel.save(fileName: filePath);
    final file = File(filePath);
    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
    return filePath;
  }
}
