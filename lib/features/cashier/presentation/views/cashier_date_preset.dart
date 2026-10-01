import 'package:mepov/cores/helpers/app_texts.dart';

/// Périodes proposées en filtre de l'historique de caisse.
enum CashierDatePreset {
  thisWeek,
  thisMonth,
  thisYear;

  String get label => switch (this) {
    CashierDatePreset.thisWeek  => AppTexts.dateThisWeek,
    CashierDatePreset.thisMonth => AppTexts.dateThisMonth,
    CashierDatePreset.thisYear  => AppTexts.dateThisYear,
  };

  /// Bornes de la période : début inclus, fin exclue (lendemain de [now]).
  (DateTime, DateTime) range({DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final end = today.add(const Duration(days: 1));
    return switch (this) {
      CashierDatePreset.thisWeek  => (today.subtract(Duration(days: today.weekday - 1)), end),
      CashierDatePreset.thisMonth => (DateTime(current.year, current.month), end),
      CashierDatePreset.thisYear  => (DateTime(current.year), end),
    };
  }
}
