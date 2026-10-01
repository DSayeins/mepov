import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/cashier_entry.dart';

class CashierExportService {
  const CashierExportService();

  static final _dateFmt = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _fileFmt = DateFormat('yyyy-MM-dd');

  Future<String> exportToExcel(List<CashierEntry> entries) async {
    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.cashierDate,
      AppTexts.cashierPayment,
      AppTexts.cashierExpense,
      AppTexts.cashierRefund,
      AppTexts.cashierTotal,
    ]);

    for (final e in entries) {
      builder.addRow([
        _dateFmt.format(e.createdAt),
        e.payment > 0 ? Convert.numberToDisplay(e.payment) : '—',
        e.expense > 0 ? Convert.numberToDisplay(e.expense) : '—',
        e.refund  > 0 ? Convert.numberToDisplay(e.refund)  : '—',
        Convert.numberToDisplay(e.net),
      ]);
    }

    return builder.build().export(
      filename: 'caisse_${_fileFmt.format(DateTime.now())}',
      sheetName: AppTexts.cashierExportList,
      title: AppTexts.cashierTitle,
    );
  }
}
