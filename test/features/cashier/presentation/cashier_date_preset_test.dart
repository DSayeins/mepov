import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_date_preset.dart';

void main() {
  // Jeudi 1er octobre 2026, 15 h.
  final now = DateTime(2026, 10, 1, 15);
  final tomorrow = DateTime(2026, 10, 2);

  test('cette semaine : du lundi à aujourd\'hui inclus', () {
    expect(CashierDatePreset.thisWeek.range(now: now), (DateTime(2026, 9, 28), tomorrow));
  });

  test('ce mois : du 1er à aujourd\'hui inclus', () {
    expect(CashierDatePreset.thisMonth.range(now: now), (DateTime(2026, 10, 1), tomorrow));
  });

  test('cette année : du 1er janvier à aujourd\'hui inclus', () {
    expect(CashierDatePreset.thisYear.range(now: now), (DateTime(2026), tomorrow));
  });
}
