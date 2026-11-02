import 'package:intl/intl.dart';

class Convert {
  const Convert._();

  static final _dayFmt = DateFormat('EEEE d MMMM yyyy', 'fr_FR');

  // ─────────────────────────────────────────────
  //  DATE → STRING
  // ─────────────────────────────────────────────

  /// Formate une date pour un nom de fichier : `2024-06-03`.
  static String formatDateForFile(DateTime date) =>
      '${date.year}-${_pad(date.month)}-${_pad(date.day)}';

  /// Formate une date et heure pour un nom de fichier : `2024-06-03_14-30-00`.
  static String dateTimeToStringForDocument(DateTime date) =>
      '${formatDateForFile(date)}_${_pad(date.hour)}-${_pad(date.minute)}-${_pad(date.second)}';

  /// Formate une date pour l'affichage : `03/06/2024`.
  static String dateToDisplay(DateTime date) =>
      '${_pad(date.day)}/${_pad(date.month)}/${date.year}';

  /// Formate une date et heure pour l'affichage : `03/06/2024 14:30`.
  static String dateTimeToDisplay(DateTime date) =>
      '${dateToDisplay(date)} ${_pad(date.hour)}:${_pad(date.minute)}';

  /// Formate un jour en toutes lettres : `Mercredi 30 septembre 2026`.
  static String dayToDisplay(DateTime date) => capitalize(_dayFmt.format(date));

  // ─────────────────────────────────────────────
  //  STRING → DATE
  // ─────────────────────────────────────────────

  /// Parse une date au format `dd/MM/yyyy`. Retourne `null` si invalide.
  static DateTime? displayToDate(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  // ─────────────────────────────────────────────
  //  NOMBRE
  // ─────────────────────────────────────────────

  /// Formate un nombre avec séparateur de milliers : `1 234 567`.
  static String numberToDisplay(num value) {
    final parts = value.abs().toStringAsFixed(0).split('');
    final buffer = StringBuffer(value.round() < 0 ? '-' : '');
    for (int i = 0; i < parts.length; i++) {
      if (i > 0 && (parts.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(parts[i]);
    }
    return buffer.toString();
  }

  /// Formate un nombre signé avec séparateur de milliers : `+1 500`, `-1 500`, `0`.
  static String signedNumberToDisplay(num value) => '${value.round() > 0 ? '+' : ''}${numberToDisplay(value)}';

  /// Formate un montant avec décimales et séparateur : `1 234 567,00`.
  static String amountToDisplay(num value, {int decimals = 2}) {
    final fixed = value.toStringAsFixed(decimals);
    final dot = fixed.indexOf('.');
    final intPart = fixed.substring(0, dot);
    final decPart = fixed.substring(dot + 1);
    return '${numberToDisplay(int.parse(intPart))},${decPart.replaceAll('.', ',')}';
  }

  // ─────────────────────────────────────────────
  //  STRING
  // ─────────────────────────────────────────────

  /// Met la première lettre en majuscule.
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  /// Convertit une chaîne en snake_case.
  static String toSnakeCase(String value) => value
      .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)!.toLowerCase()}')
      .replaceAll(RegExp(r'^_'), '');

  // ─────────────────────────────────────────────
  //  INTERNE
  // ─────────────────────────────────────────────

  static String _pad(int value) => value.toString().padLeft(2, '0');
}
