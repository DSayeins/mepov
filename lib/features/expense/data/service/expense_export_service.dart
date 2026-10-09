import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/expense.dart';

class ExpenseExportService {
  const ExpenseExportService();

  static final _dateFmt = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _fileFmt = DateFormat('yyyy-MM-dd');

  /// Exporte [expenses] vers Excel — une ligne par dépense.
  Future<String> exportToExcel(List<Expense> expenses) async {
    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.expenseDate,
      AppTexts.expenseCategory,
      AppTexts.expenseDescription,
      AppTexts.expensePaymentMethod,
      '${AppTexts.expenseAmount} (${AppTexts.currency})',
    ]);

    for (final e in expenses) {
      builder.addRow([
        _dateFmt.format(e.createdAt),
        e.category,
        e.description ?? '',
        e.paymentMethod.label,
        e.amount,
      ]);
    }

    return builder.build().export(
      filename: 'depenses_${_fileFmt.format(DateTime.now())}',
      sheetName: AppTexts.expenseTitle,
    );
  }

  /// Agrège [expenses] par catégorie et exporte le récapitulatif.
  Future<String> exportCategorySummary(List<Expense> expenses) async {
    // Agrégation : category → {count, total}
    final Map<String, ({int count, int total})> agg = {};
    for (final e in expenses) {
      final prev = agg[e.category];
      agg[e.category] = prev == null
          ? (count: 1, total: e.amount)
          : (count: prev.count + 1, total: prev.total + e.amount);
    }

    final sorted = agg.entries.toList()
      ..sort((a, b) => b.value.total.compareTo(a.value.total));

    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.expenseCategory,
      'Nb. dépenses',
      '${AppTexts.expenseAmount} total (${AppTexts.currency})',
    ]);

    for (final entry in sorted) {
      builder.addRow([
        entry.key,
        entry.value.count,
        entry.value.total,
      ]);
    }

    return builder.build().export(
      filename: 'depenses_categories_${_fileFmt.format(DateTime.now())}',
      sheetName: AppTexts.expenseTitle,
    );
  }
}
