import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/helpers/convert.dart';

void main() {
  test('dayToDisplay : jour en toutes lettres, avec majuscule', () async {
    await initializeDateFormatting('fr_FR');
    expect(Convert.dayToDisplay(DateTime(2026, 9, 30, 15)), 'Mercredi 30 septembre 2026');
  });

  group('numberToDisplay', () {
    test('sépare les milliers', () {
      expect(Convert.numberToDisplay(0), '0');
      expect(Convert.numberToDisplay(500), '500');
      expect(Convert.numberToDisplay(1234567), '1 234 567');
    });

    test('garde le signe collé au nombre pour les négatifs', () {
      expect(Convert.numberToDisplay(-500), '-500');
      expect(Convert.numberToDisplay(-5000), '-5 000');
      expect(Convert.numberToDisplay(-500000), '-500 000');
    });
  });

  group('signedNumberToDisplay', () {
    test('positif : signe +', () => expect(Convert.signedNumberToDisplay(1500), '+1 500'));
    test('négatif : signe -', () => expect(Convert.signedNumberToDisplay(-1500), '-1 500'));
    test('zéro : sans signe', () => expect(Convert.signedNumberToDisplay(0), '0'));
  });
}
