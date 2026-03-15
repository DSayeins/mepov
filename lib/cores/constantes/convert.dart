import 'package:intl/intl.dart';

class Convert {
  static final _currencyFormatter = NumberFormat.simpleCurrency(locale: 'fr_NE', name: 'CFA', decimalDigits: 0);

  static final _dateTimeFormatter = DateFormat("y/MM/dd");

  static String intToCurrency(int value) {
    return _currencyFormatter.format(value);
  }

  static int currencyToInt(String value) {
    final toString = value.replaceAll(RegExp(r"[^0-9]"), '');

    if (toString.isEmpty) {
      return 0;
    }

    return int.parse(toString);
  }

  static int toint(String value) {
    final toString = value.replaceAll(RegExp(r"[^0-9]"), '');

    if (toString.isEmpty) {
      return 0;
    }

    return int.parse(toString);
  }

  static DateTime stringToDate(String value, {String format = 'dd/MM/yyyy'}) {
    final dateformat = DateFormat(format);
    return dateformat.parse(value);
  }

  static String dateToString(DateTime date) {
    final format = DateFormat('y/MM/dd');
    return format.format(date);
  }

  static String dateToStringForDocument(DateTime date) {
    final format = DateFormat('y MM dd');
    return format.format(date);
  }

  static DateTime dateTimeToDate(DateTime dateTime) {
    final stringvalue = dateTime.toString();
    final tab = stringvalue.split(' ');
    final date = DateTime.parse(tab[0]);
    return date;
  }

  static int dateTimeToint(DateTime dateTime) {
    final date = _dateTimeFormatter.format(dateTime);
    return _dateTimeFormatter.parse(date).millisecondsSinceEpoch;
  }
}
