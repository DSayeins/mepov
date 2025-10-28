import 'package:intl/intl.dart';

class Convert {
  static String toCurrency(int value) {
    final currencyFormatter = NumberFormat.simpleCurrency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return currencyFormatter.format(value);
  }

  static int fromCurrencyToInt(String value) {
    return int.parse(value.replaceAll(RegExp(r"[^0-9]"), ''));
  }

  static DateTime fromStringToDate(String value) {
    final dateformat = DateFormat('dd/MM/yyyy');
    return dateformat.parse(value);
  }

  static String fromDateToString(DateTime date) {
    final format = DateFormat('yy MM dd');
    return format.format(date);
  }
}
