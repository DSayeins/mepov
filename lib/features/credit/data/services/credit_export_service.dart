import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/sale.dart';

class CreditExportService {
  const CreditExportService();

  Future<String> exportClient(Client client) async {
    final sales = client.sales ?? [];
    final builder = ExcelDataBuilder()
        .withHeaders([
          AppTexts.creditDate,
          AppTexts.saleTotal,
          AppTexts.creditPaid,
          AppTexts.creditRemain,
          AppTexts.saleStatus,
          AppTexts.saleItemProduct,
          AppTexts.saleItemQty,
          AppTexts.saleItemUnitPrice,
          AppTexts.saleItemSubtotal,
        ]);

    for (final sale in sales) {
      final items = sale.items ?? [];
      if (items.isEmpty) {
        builder.addRow([
          _formatDate(sale.createdAt),
          sale.total,
          sale.paidAmount,
          sale.remainingAmount,
          _statusLabel(sale),
          '', '', '', '',
        ]);
      } else {
        for (int i = 0; i < items.length; i++) {
          final item = items[i];
          builder.addRow([
            i == 0 ? _formatDate(sale.createdAt) : '',
            i == 0 ? sale.total                  : '',
            i == 0 ? sale.paidAmount              : '',
            i == 0 ? sale.remainingAmount         : '',
            i == 0 ? _statusLabel(sale)           : '',
            item.productName,
            item.quantity,
            item.unitPrice,
            item.subtotal,
          ]);
        }
      }
    }

    return builder.build().export(
      filename: 'credits_${client.name.replaceAll(' ', '_')}',
      sheetName: AppTexts.creditTitle,
    );
  }

  static String _formatDate(DateTime dt) =>
      DateFormat('dd/MM/yyyy', 'fr_FR').format(dt);

  static String _statusLabel(Sale sale) => sale.status == SaleStatus.completed
      ? AppTexts.saleCompleted
      : AppTexts.saleDeferred;
}
