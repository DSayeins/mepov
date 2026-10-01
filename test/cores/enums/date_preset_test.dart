import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/enums/date_preset.dart';

void main() {
  // Jeudi 1er octobre 2026, 15 h.
  final now = DateTime(2026, 10, 1, 15);
  final tomorrow = DateTime(2026, 10, 2);

  test('aujourd\'hui : la journée entière', () {
    expect(DatePreset.today.range(now: now), (DateTime(2026, 10, 1), tomorrow));
  });

  test('hier : la veille entière', () {
    expect(DatePreset.yesterday.range(now: now), (DateTime(2026, 9, 30), DateTime(2026, 10, 1)));
  });

  test('cette semaine : du lundi à aujourd\'hui inclus', () {
    expect(DatePreset.thisWeek.range(now: now), (DateTime(2026, 9, 28), tomorrow));
  });

  test('ce mois : du 1er à aujourd\'hui inclus', () {
    expect(DatePreset.thisMonth.range(now: now), (DateTime(2026, 10, 1), tomorrow));
  });

  test('cette année : du 1er janvier à aujourd\'hui inclus', () {
    expect(DatePreset.thisYear.range(now: now), (DateTime(2026), tomorrow));
  });
}
