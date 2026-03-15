import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/expense_summary.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// ─────────────────────────────────────────────
//  EXPENSE CONTROLLER
//  Gestion des dépenses et exports
// ─────────────────────────────────────────────

class ExpenseController {
  final _expenseRequest = ExpenseRequest();
  final _cashierRequest = CashierRequest();

  // ───────────────────────────────────────────
  //  CRUD OPÉRATIONS
  // ───────────────────────────────────────────

  /// Retourne toutes les dépenses
  Future<List<Expense>> getAll() async {
    return await _expenseRequest.getAll();
  }

  /// Retourne les dépenses d'une caisse
  Future<List<Expense>> getByCashier(int cashierId) async {
    return await _expenseRequest.getByCashier(cashierId);
  }

  /// Ajoute une nouvelle dépense
  Future<void> store(Expense expense) async {
    final cashier = await _getActiveCashier();

    // Mise à jour de la caisse
    await _updateCashierExpenses(cashier, expense.amount);

    // Enregistrement de la dépense
    final newExpense = expense.copyWith(cashierId: cashier.id, date: DateTime.now());
    await _expenseRequest.store(newExpense.toMap());
  }

  /// Met à jour une dépense existante
  Future<void> update(Expense expense) async {
    final cashier = await _getActiveCashier();

    // Récupérer l'ancienne dépense pour ajuster le total
    final oldExpense = await _expenseRequest.getById(expense.id);
    if (oldExpense == null) {
      throw CustomException(message: 'Dépense introuvable');
    }

    // Calculer la différence
    final difference = expense.amount - oldExpense.amount;

    // Mettre à jour la caisse avec la différence
    if (difference != 0) {
      await _updateCashierExpenses(cashier, difference);
    }

    // Mettre à jour la dépense
    await _expenseRequest.update(expense.id, expense.toMap());
  }

  /// Supprime une dépense
  Future<void> delete(int id) async {
    final cashier = await _getActiveCashier();

    final expense = await _expenseRequest.getById(id);
    if (expense == null) {
      throw CustomException(message: AppTexts.errorNotFound);
    }

    // Rembourser la caisse
    await _updateCashierExpenses(cashier, -expense.amount);

    // Supprimer la dépense
    await _expenseRequest.delete(id);
  }

  // ───────────────────────────────────────────
  //  RÉSUMÉS ET STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le résumé des dépenses par description
  Future<List<ExpenseSummary>> getSummary() async {
    return await _expenseRequest.getSummary();
  }

  /// Calcule le total des dépenses pour une caisse
  Future<int> getTotalForCashier(int cashierId) async {
    final expenses = await getByCashier(cashierId);
    return expenses.fold<int>(0, (sum, e) => sum + e.amount);
  }

  /// Retourne les dépenses triées par montant
  Future<List<Expense>> getSortedByAmount({bool ascending = false}) async {
    final expenses = await getAll();
    expenses.sort((a, b) => ascending ? a.amount - b.amount : b.amount - a.amount);
    return expenses;
  }

  /// Filtre les dépenses par période
  Future<List<Expense>> filterByDate(DateTime start, DateTime end) async {
    final expenses = await getAll();
    return expenses
        .where(
          (e) =>
              e.date.isAfter(start.subtract(const Duration(days: 1))) &&
              e.date.isBefore(end.add(const Duration(days: 1))),
        )
        .toList();
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  /// Exporte les dépenses vers Excel
  Future<String> exportToExcel(List<Expense> expenses) async {
    final directory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    final filePath = path.join(directory.path, '$date Liste des dépenses.xlsx');

    final excel = Excel.createExcel();
    final sheet = excel['Dépenses'];
    excel.delete('Sheet1');

    // En-têtes
    _appendRow(sheet, ['', 'Description', 'Montant', 'Date']);

    // Données
    for (var i = 0; i < expenses.length; i++) {
      final e = expenses[i];
      _appendRow(sheet, [i + 1, e.description, e.amount, e.date]);
    }

    // Sauvegarder
    return _saveExcel(excel, filePath);
  }

  /// Exporte le résumé des dépenses
  Future<String> exportSummaryToExcel(List<ExpenseSummary> summaries) async {
    final directory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    final filePath = path.join(directory.path, '$date Résumé des dépenses.xlsx');

    final excel = Excel.createExcel();
    final sheet = excel['Résumé'];
    excel.delete('Sheet1');

    // En-têtes
    _appendRow(sheet, ['', 'Description', 'Total']);

    // Données
    int total = 0;
    for (var i = 0; i < summaries.length; i++) {
      final s = summaries[i];
      total += s.amount;
      _appendRow(sheet, [i + 1, s.description, s.amount]);
    }

    // Total général
    _appendRow(sheet, [], empty: true);
    _appendRow(sheet, ['Total général', '', total]);

    // Sauvegarder
    return _saveExcel(excel, filePath);
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Retourne la caisse active ou lève une exception
  Future<dynamic> _getActiveCashier() async {
    final cashier = await _cashierRequest.getLast();
    if (cashier == null) {
      throw CustomException(message: 'Aucune caisse active trouvée');
    }
    return cashier;
  }

  /// Met à jour les dépenses et le total de la caisse
  Future<void> _updateCashierExpenses(dynamic cashier, int amount) async {
    final updatedCashier = cashier.copyWith(expense: cashier.expense + amount, total: cashier.total - amount);

    await _cashierRequest.update(cashier.id, updatedCashier.toMap());
  }

  /// Ajoute une ligne dans une sheet Excel
  void _appendRow(Sheet sheet, List<dynamic> data, {bool empty = false}) {
    if (empty) {
      sheet.appendRow([]);
      return;
    }
    sheet.appendRow(data.map((value) => _toCellValue(value)).toList() as List<CellValue?>);
  }

  /// Convertit une valeur en CellValue
  dynamic _toCellValue(dynamic value) {
    if (value is int) return IntCellValue(value);
    if (value is String) return TextCellValue(value);
    if (value is DateTime) return DateCellValue.fromDateTime(value);
    if (value is TextCellValue || value is IntCellValue || value is DateCellValue) return value;
    return TextCellValue(value?.toString() ?? '');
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
