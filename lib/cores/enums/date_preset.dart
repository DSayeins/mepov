import 'package:mepov/cores/helpers/app_texts.dart';

/// Périodes prédéfinies proposées dans les filtres de date.
enum DatePreset {
  thisWeek,
  thisMonth,
  thisYear;

  String get label => switch (this) {
    DatePreset.thisWeek  => AppTexts.dateThisWeek,
    DatePreset.thisMonth => AppTexts.dateThisMonth,
    DatePreset.thisYear  => AppTexts.dateThisYear,
  };

  /// Bornes de la période : début inclus, fin exclue (lendemain de [now]).
  (DateTime, DateTime) range({DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final end = today.add(const Duration(days: 1));
    return switch (this) {
      DatePreset.thisWeek  => (today.subtract(Duration(days: today.weekday - 1)), end),
      DatePreset.thisMonth => (DateTime(current.year, current.month), end),
      DatePreset.thisYear  => (DateTime(current.year), end),
    };
  }
}
