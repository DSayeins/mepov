import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/payment_method.dart';

class CashierExportService {
  const CashierExportService();

  static final _dateFmt = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _fileFmt = DateFormat('yyyy-MM-dd');

  Future<String> exportToExcel(List<CashierEntry> entries) async {
    String amount(int value) => value != 0 ? Convert.numberToDisplay(value) : '—';

    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.cashierDate,
      AppTexts.cashierPayment,
      for (final method in PaymentMethod.values) method.label,
      AppTexts.cashierExpense,
      AppTexts.cashierRefund,
      AppTexts.cashierTotal,
      AppTexts.cashierCashBalance,
    ]);

    for (final e in entries) {
      builder.addRow([
        _dateFmt.format(e.createdAt),
        amount(e.payment),
        for (final method in PaymentMethod.values) amount(e.paymentsByMethod[method] ?? 0),
        amount(e.expense),
        amount(e.refund),
        Convert.numberToDisplay(e.net),
        Convert.numberToDisplay(e.cashBalance),
      ]);
    }

    return builder.build().export(
      filename: 'caisse_${_fileFmt.format(DateTime.now())}',
      sheetName: AppTexts.cashierExportList,
      title: AppTexts.cashierTitle,
    );
  }
}
