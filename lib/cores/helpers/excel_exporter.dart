import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// ─────────────────────────────────────────────
//  EXCEL EXPORTER
//  Classe générique pour exporter vers Excel
// ─────────────────────────────────────────────

class ExcelExporter {
  /// Exporte des données vers un fichier Excel.
  ///
  /// [filename]    — Nom du fichier (sans extension).
  /// [sheetName]   — Nom de la feuille (défaut : `'Données'`).
  /// [headers]     — En-têtes des colonnes.
  /// [rows]        — Données à exporter.
  /// [headerStyle] — Style optionnel appliqué à la ligne d'en-têtes.
  ///
  /// Retourne le chemin complet du fichier généré.
  static Future<String> export({
    required String filename,
    String sheetName = 'Données',
    String? title,
    required List<String> headers,
    required List<List<dynamic>> rows,
    CellStyle? headerStyle,
  }) async {
    final filePath = await _makePath('$filename.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel[sheetName];
    excel.delete('Sheet1');

    if (title != null) {
      _appendRow(sheet, [title]);
    }

    _appendRow(sheet, headers);

    if (headerStyle != null) {
      _applyStyleToRow(sheet, 0, headerStyle);
    }

    for (final row in rows) {
      _appendRow(sheet, row);
    }

    return _saveExcel(excel, filePath);
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  static Future<String> _makePath(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    final date = Convert.formatDateForFile(DateTime.now());
    return path.join(directory.path, '$date $name');
  }

  static void _appendRow(Sheet sheet, List<dynamic> data) {
    // ✅ _toCellValue retourne CellValue? — plus besoin de cast
    sheet.appendRow(data.map(_toCellValue).toList());
  }

  static void _applyStyleToRow(Sheet sheet, int rowIndex, CellStyle style) {
    for (final cell in sheet.row(rowIndex)) {
      cell?.cellStyle = style;
    }
  }

  /// ✅ Retourne CellValue? au lieu de dynamic
  static CellValue? _toCellValue(dynamic value) {
    if (value == null) return null;
    if (value is CellValue) return value; // déjà converti
    if (value is int) return IntCellValue(value);
    if (value is double) return DoubleCellValue(value);
    if (value is DateTime) return DateCellValue.fromDateTime(value);
    return TextCellValue(value.toString());
  }

  static String _saveExcel(Excel excel, String filePath) {
    final bytes = excel.save(fileName: filePath);
    final file = File(filePath);
    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
    return filePath;
  }
}

// ─────────────────────────────────────────────
//  EXCEL DATA BUILDER
//  Fluent builder pour préparer les données
// ─────────────────────────────────────────────

class ExcelDataBuilder<T> {
  final List<String> _headers = [];
  final List<List<dynamic>> _rows = [];

  /// Définit les en-têtes des colonnes.
  ExcelDataBuilder<T> withHeaders(List<String> headers) {
    _headers.addAll(headers);
    return this;
  }

  /// Ajoute une ligne.
  ExcelDataBuilder<T> addRow(List<dynamic> row) {
    _rows.add(row);
    return this;
  }

  /// Ajoute plusieurs lignes.
  ExcelDataBuilder<T> addRows(List<List<dynamic>> rows) {
    _rows.addAll(rows);
    return this;
  }

  /// Ajoute des lignes depuis une liste d'objets via [mapper].
  ExcelDataBuilder<T> addFromList<U>(List<U> items, List<dynamic> Function(U item) mapper) {
    for (final item in items) {
      _rows.add(mapper(item));
    }
    return this;
  }

  /// Construit les données prêtes à l'export.
  ExcelExportData build() => ExcelExportData(headers: _headers, rows: _rows);
}

// ─────────────────────────────────────────────
//  EXCEL EXPORT DATA
//  Données prêtes à être exportées
// ─────────────────────────────────────────────

class ExcelExportData {
  const ExcelExportData({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<dynamic>> rows;

  Future<String> export({required String filename, String sheetName = 'Données', String? title, CellStyle? headerStyle}) {
    return ExcelExporter.export(
      filename: filename,
      sheetName: sheetName,
      title: title,
      headers: headers,
      rows: rows,
      headerStyle: headerStyle,
    );
  }
}
