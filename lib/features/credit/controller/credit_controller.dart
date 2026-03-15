import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/credit_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// ─────────────────────────────────────────────
//  CREDIT CONTROLLER
//  Gestion des crédits et paiements
// ─────────────────────────────────────────────

class CreditController {
  final _creditRequest = CreditRequest();
  final _paymentRequest = PaymentRequest();
  final _saleRequest = SaleRequest();
  final _cashierRequest = CashierRequest();

  // ───────────────────────────────────────────
  //  CRÉDITS - CRUD
  // ───────────────────────────────────────────

  /// Retourne tous les crédits
  Future<List<CreditData>> getAllCredits() async {
    return await _creditRequest.getAllCredits();
  }

  /// Retourne un crédit par son ID
  Future<CreditData?> getCreditById(int id) async {
    return await _creditRequest.getCreditData(id);
  }

  /// Retourne les crédits en cours (non payés)
  Future<List<CreditData>> getActiveCredits() async {
    final credits = await getAllCredits();
    return credits.where((c) => c.remain > 0).toList();
  }

  /// Retourne les crédits soldés
  Future<List<CreditData>> getCompletedCredits() async {
    final credits = await getAllCredits();
    return credits.where((c) => c.remain <= 0).toList();
  }

  /// Calcule le total des crédits restants
  Future<int> getTotalRemaining() async {
    final credits = await getAllCredits();
    return credits.fold<int>(0, (sum, c) => sum + c.remain);
  }

  /// Filtre les crédits par client
  Future<List<CreditData>> filterByCustomer(String firstname, String lastname) async {
    final credits = await getAllCredits();
    return credits
        .where(
          (c) =>
              c.firstname.toLowerCase() == firstname.toLowerCase() &&
              c.lastname.toLowerCase() == lastname.toLowerCase(),
        )
        .toList();
  }

  /// Recherche de crédits par nom ou téléphone
  Future<List<CreditData>> searchCredits(String query) async {
    if (query.isEmpty) return await getAllCredits();

    final lowerQuery = query.toLowerCase();
    final credits = await getAllCredits();
    return credits
        .where(
          (c) =>
              c.firstname.toLowerCase().contains(lowerQuery) ||
              c.lastname.toLowerCase().contains(lowerQuery) ||
              c.phone.contains(lowerQuery),
        )
        .toList();
  }

  // ───────────────────────────────────────────
  //  PAIEMENTS DE CRÉDIT
  // ───────────────────────────────────────────

  /// Retourne les paiements d'un crédit
  Future<List<Payment>> getPayments(int saleId) async {
    return await _paymentRequest.getBySale(saleId);
  }

  /// Ajoute un paiement pour un crédit
  Future<void> addPayment(Payment payment) async {
    // Récupérer la caisse active
    final cashier = await _cashierRequest.getLast();
    if (cashier == null) {
      throw CustomException(message: 'Aucune caisse active trouvée');
    }

    // Récupérer la vente
    final sale = await _saleRequest.getOne(payment.saleId);

    // Vérifier que le paiement n'excède pas le reste
    if (payment.amount > sale.remain) {
      throw CustomException(message: 'Le montant ne peut pas dépasser le reste à payer');
    }

    // Enregistrer le paiement
    final newPayment = payment.copyWith(date: DateTime.now(), cashierId: cashier.id);
    await _paymentRequest.store(newPayment.toMap());

    // Mettre à jour la caisse
    await _updateCashier(cashier, payment.amount);

    // Mettre à jour la vente
    final newRemain = sale.remain - payment.amount;
    if (newRemain <= 0) {
      await _saleRequest.update(sale.id, sale.copyWith(status: 'payé', remain: 0).toMap());
    } else {
      await _saleRequest.update(sale.id, sale.copyWith(remain: newRemain).toMap());
    }
  }

  /// Met à jour un paiement existant
  Future<void> updatePayment(Payment payment) async {
    await _paymentRequest.update(payment.id, payment.toMap());
  }

  /// Supprime un paiement
  Future<void> deletePayment(int paymentId) async {
    final payment = await _paymentRequest.getOne(paymentId);

    // Récupérer la caisse et rembourser
    final cashier = await _cashierRequest.getLast();
    if (cashier != null) {
      await _cashierRequest.update(
        cashier.id,
        cashier.copyWith(payment: cashier.payment - payment.amount, total: cashier.total - payment.amount).toMap(),
      );
    }

    // Récupérer la vente et recalculer le reste
    final sale = await _saleRequest.getOne(payment.saleId);
    final newRemain = sale.remain + payment.amount;
    await _saleRequest.update(
      sale.id,
      sale.copyWith(remain: newRemain, status: newRemain > 0 ? 'en cours' : 'payé').toMap(),
    );

    // Supprimer le paiement
    await _paymentRequest.delete(paymentId);
  }

  // ───────────────────────────────────────────
  //  STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le nombre total de crédits
  Future<int> getCreditsCount() async {
    final credits = await getAllCredits();
    return credits.length;
  }

  /// Retourne le nombre de crédits en cours
  Future<int> getActiveCreditsCount() async {
    final activeCredits = await getActiveCredits();
    return activeCredits.length;
  }

  /// Retourne le taux de recouvrement (crédits soldés / total)
  Future<double> getRecoveryRate() async {
    final allCredits = await getAllCredits();
    if (allCredits.isEmpty) return 0.0;

    final completedCredits = await getCompletedCredits();
    return (completedCredits.length / allCredits.length) * 100;
  }

  /// Retourne les crédits par statut
  Future<Map<String, List<CreditData>>> getCreditsByStatus() async {
    final credits = await getAllCredits();
    final active = <CreditData>[];
    final completed = <CreditData>[];

    for (final credit in credits) {
      if (credit.remain <= 0) {
        completed.add(credit);
      } else {
        active.add(credit);
      }
    }

    return {'active': active, 'completed': completed};
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  /// Exporte la liste des crédits
  Future<String> exportCredits(List<CreditData> credits) async {
    final filePath = await _makePath('Liste des crédits.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Crédits'];
    excel.delete('Sheet1');

    // En-têtes
    _appendRow(sheet, ['', 'Client', 'Téléphone', 'Brut', 'Réduction', 'Net', 'Restant', 'Statut']);

    // Données
    for (var i = 0; i < credits.length; i++) {
      final c = credits[i];
      _appendRow(sheet, [
        i + 1,
        '${c.firstname} ${c.lastname}',
        c.phone,
        c.brut,
        c.discount,
        c.net,
        c.remain,
        c.status,
      ]);
    }

    return _saveExcel(excel, filePath);
  }

  /// Exporte les paiements d'un crédit
  Future<String> exportCreditPayments(CreditData credit, List<Payment> payments) async {
    final filePath = await _makePath('Paiements crédit.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Paiements'];
    excel.delete('Sheet1');

    // Infos client
    _appendRow(sheet, ['Client:', '${credit.firstname} ${credit.lastname}']);
    _appendRow(sheet, ['Téléphone:', credit.phone]);
    _appendRow(sheet, ['Brut:', Convert.intToCurrency(credit.brut)]);
    _appendRow(sheet, ['Réduction:', Convert.intToCurrency(credit.discount)]);
    _appendRow(sheet, ['Net:', Convert.intToCurrency(credit.net)]);
    _appendRow(sheet, ['Restant:', Convert.intToCurrency(credit.remain)]);
    _appendRow(sheet, ['Statut:', credit.status]);
    _appendRow(sheet, []);

    // En-têtes
    _appendRow(sheet, ['', 'Méthode', 'Montant', 'Date']);

    // Paiements
    for (var i = 0; i < payments.length; i++) {
      final p = payments[i];
      _appendRow(sheet, [i + 1, p.method, p.amount, p.date]);
    }

    return _saveExcel(excel, filePath);
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Met à jour la caisse avec un paiement
  Future<void> _updateCashier(dynamic cashier, int amount) async {
    final updatedCashier = cashier.copyWith(payment: cashier.payment + amount, total: cashier.total + amount);
    await _cashierRequest.update(cashier.id, updatedCashier.toMap());
  }

  /// Génère le chemin du fichier
  Future<String> _makePath(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    return path.join(directory.path, '$date $name');
  }

  /// Ajoute une ligne dans une sheet Excel
  void _appendRow(Sheet sheet, List<dynamic> data) {
    sheet.appendRow(data.map<CellValue?>(_toCellValue).toList());
  }

  /// Convertit une valeur en CellValue
  CellValue? _toCellValue(dynamic value) {
    if (value == null) return null;
    if (value is int) return IntCellValue(value);
    if (value is String) return TextCellValue(value);
    if (value is DateTime) return DateCellValue.fromDateTime(value);
    if (value is CellValue) return value;
    return TextCellValue(value.toString());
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
