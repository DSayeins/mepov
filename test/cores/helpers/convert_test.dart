import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/convert.dart';

void main() {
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
}
