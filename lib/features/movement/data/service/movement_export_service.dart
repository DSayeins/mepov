import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/movement.dart';

class MovementExportService {
  const MovementExportService();

  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
  static final _fileFmt = DateFormat('yyyy-MM-dd');

  Future<String> exportToExcel(String productName, List<Movement> movements) async {
    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.expenseDate,
      AppTexts.movementType,
      AppTexts.productQuantity,
      AppTexts.movementOrigin,
      AppTexts.movementDestination,
      AppTexts.movementReason,
    ]);

    for (final m in movements) {
      final type = switch (m.type) {
        MovementType.stockIn => AppTexts.movementStockIn,
        MovementType.stockOut => AppTexts.movementStockOut,
        MovementType.adjustment => AppTexts.movementAdjustment,
      };

      builder.addRow([
        _dateFmt.format(m.createdAt),
        type,
        m.quantity,
        m.origin ?? '',
        m.destination ?? '',
        m.reason ?? '',
      ]);
    }

    final safeName = productName.replaceAll(RegExp(r'[^\w]'), '_').toLowerCase();

    return builder.build().export(
      filename: 'mouvements_${safeName}_${_fileFmt.format(DateTime.now())}',
      sheetName: productName,
      title: productName,
    );
  }
}
