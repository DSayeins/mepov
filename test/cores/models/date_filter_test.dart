import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/models/date_filter.dart';

void main() {
  final now = DateTime(2026, 10, 1, 15);
  final september = DateFilter.custom(DateTimeRange(start: DateTime(2026, 9, 1), end: DateTime(2026, 9, 30)));

  test('sans filtre : pas de bornes, toute date est retenue', () {
    const filter = DateFilter.none();
    expect(filter.bounds(now: now), isNull);
    expect(filter.contains(DateTime(1999), now: now), isTrue);
    expect(filter.isActive, isFalse);
  });

  test('préréglage : bornes du préréglage', () {
    expect(const DateFilter.preset(DatePreset.today).bounds(now: now), DatePreset.today.range(now: now));
  });

  test('plage personnalisée : jours de début et de fin inclus', () {
    expect(september.bounds(now: now), (DateTime(2026, 9, 1), DateTime(2026, 10, 1)));
    expect(september.contains(DateTime(2026, 9, 30, 23, 59), now: now), isTrue);
    expect(september.contains(DateTime(2026, 10, 1), now: now), isFalse);
    expect(september.contains(DateTime(2026, 8, 31, 23, 59), now: now), isFalse);
  });

  test('un clic sur le préréglage actif désactive le filtre', () {
    const week = DateFilter.preset(DatePreset.thisWeek);
    expect(week.toggle(DatePreset.thisWeek), const DateFilter.none());
    expect(week.toggle(DatePreset.today), const DateFilter.preset(DatePreset.today));
  });

  test('choisir un préréglage remplace la plage personnalisée', () {
    expect(september.toggle(DatePreset.today), const DateFilter.preset(DatePreset.today));
  });

  test('libellé : rien sans filtre, le préréglage, ou les jours de la plage', () async {
    await initializeDateFormatting('fr_FR');
    expect(const DateFilter.none().label, isNull);
    expect(const DateFilter.preset(DatePreset.thisMonth).label, DatePreset.thisMonth.label);
    expect(september.label, '01/09/2026 – 30/09/2026');
  });
}
