import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/date_bounds.dart';

void main() {
  test('inclut le dernier jour entier : la fin est le lendemain à minuit', () {
    expect(
      DateBounds.ofDays(DateTime(2026, 9, 1), DateTime(2026, 9, 30)),
      (DateTime(2026, 9, 1), DateTime(2026, 10, 1)),
    );
  });

  test('ignore les heures des dates choisies', () {
    expect(
      DateBounds.ofDays(DateTime(2026, 10, 1, 14, 30), DateTime(2026, 10, 1, 9)),
      (DateTime(2026, 10, 1), DateTime(2026, 10, 2)),
    );
  });
}
