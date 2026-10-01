/// Conversion de jours choisis en bornes de requête.
abstract class DateBounds {
  /// Bornes couvrant les jours [first] à [last] inclus :
  /// début à minuit de [first], fin exclue à minuit le lendemain de [last].
  static (DateTime, DateTime) ofDays(DateTime first, DateTime last) => (
    DateTime(first.year, first.month, first.day),
    DateTime(last.year, last.month, last.day + 1),
  );
}
