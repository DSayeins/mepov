import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/models/stock_value.dart';

void main() {
  Product product(String id, {required int quantity, int price = 1000, int? purchasePrice}) => Product(
    id: id, name: id, price: price, purchasePrice: purchasePrice, quantity: quantity, createdAt: DateTime(2026, 10),
  );

  test("valeurs au prix d'achat et au prix de vente des articles en stock", () {
    final value = StockValue.of([
      product('a', quantity: 3, price: 1000, purchasePrice: 600),
      product('b', quantity: 2, price: 500, purchasePrice: 300),
    ]);
    expect(value, const StockValue(purchase: 2400, sale: 4000, missingPurchasePrice: 0));
  });

  test("un article sans prix d'achat est compté au prix de vente seulement, et signalé", () {
    final value = StockValue.of([
      product('a', quantity: 3, price: 1000, purchasePrice: 600),
      product('b', quantity: 2, price: 500),
    ]);
    expect(value, const StockValue(purchase: 1800, sale: 4000, missingPurchasePrice: 1));
  });

  test("un stock nul ou négatif ne fait pas baisser la valeur et n'est pas signalé", () {
    final value = StockValue.of([
      product('a', quantity: 3, price: 1000, purchasePrice: 600),
      product('b', quantity: -4, price: 500),
      product('c', quantity: 0, price: 800),
    ]);
    expect(value, const StockValue(purchase: 1800, sale: 3000, missingPurchasePrice: 0));
  });
}
