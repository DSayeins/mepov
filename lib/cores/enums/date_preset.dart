import 'package:mepov/cores/helpers/app_texts.dart';

/// Périodes prédéfinies proposées dans les filtres de date.
enum DatePreset {
  today,
  yesterday,
  thisWeek,
  thisMonth,
  thisYear;

  String get label => switch (this) {
    DatePreset.today     => AppTexts.dateToday,
    DatePreset.yesterday => AppTexts.dateYesterday,
    DatePreset.thisWeek  => AppTexts.dateThisWeek,
    DatePreset.thisMonth => AppTexts.dateThisMonth,
    DatePreset.thisYear  => AppTexts.dateThisYear,
  };

  /// Bornes de la période : début inclus, fin exclue.
  (DateTime, DateTime) range({DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final tomorrow = today.add(const Duration(days: 1));
    return switch (this) {
      DatePreset.today     => (today, tomorrow),
      DatePreset.yesterday => (today.subtract(const Duration(days: 1)), today),
      DatePreset.thisWeek  => (today.subtract(Duration(days: today.weekday - 1)), tomorrow),
      DatePreset.thisMonth => (DateTime(current.year, current.month), tomorrow),
      DatePreset.thisYear  => (DateTime(current.year), tomorrow),
    };
  }
}
