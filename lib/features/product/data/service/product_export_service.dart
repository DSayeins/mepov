import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mepov/cores/models/product.dart';

class ProductExportService {
  /// Génère un fichier Excel à partir de [products] et demande à l'utilisateur
  /// où le sauvegarder. Retourne le chemin du fichier ou null si annulé.
  Future<String?> exportToExcel(List<Product> products) async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Exporter les articles',
      fileName: 'articles_${DateTime.now().toIso8601String().substring(0, 10)}.xlsx',
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (path == null) return null;

    final workbook = Excel.createExcel();
    workbook.rename('Sheet1', 'Articles');
    final sheet = workbook['Articles'];

    sheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Nom'),
      TextCellValue('Prix (XOF)'),
      TextCellValue('Prix d\'achat (XOF)'),
      TextCellValue('Quantité'),
      TextCellValue('Seuil d\'alerte'),
      TextCellValue('Code-barres'),
      TextCellValue('Description'),
    ]);

    for (final p in products) {
      sheet.appendRow([
        TextCellValue(p.id),
        TextCellValue(p.name),
        IntCellValue(p.price),
        p.purchasePrice == null ? TextCellValue('') : IntCellValue(p.purchasePrice!),
        IntCellValue(p.quantity),
        IntCellValue(p.alertThreshold),
        TextCellValue(p.barcode ?? ''),
        TextCellValue(p.description ?? ''),
      ]);
    }

    final bytes = workbook.save()!;
    await File(path).writeAsBytes(bytes);
    return path;
  }
}
