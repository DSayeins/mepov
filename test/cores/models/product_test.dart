import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/product.dart';

void main() {
  Product withStock(int quantity) =>
      Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: quantity, createdAt: DateTime(2026, 10));

  test('rupture : stock nul ou négatif (transfert envoyé au-delà du stock)', () {
    expect(withStock(0).isOutOfStock, isTrue);
    expect(withStock(-4).isOutOfStock, isTrue);
    expect(withStock(1).isOutOfStock, isFalse);
  });
}
