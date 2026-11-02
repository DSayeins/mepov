import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/sale/presentation/views/sale_history_view.dart';

void main() {
  final sale = Sale(
    id: 's1',
    type: SaleType.credit,
    status: SaleStatus.deferred,
    total: 12500,
    createdAt: DateTime(2026, 11, 2),
    client: Client(id: 'c1', name: 'Awa Diop', phone: '77 123 45 67', createdAt: DateTime(2026)),
    items: const [
      SaleItem(id: 'i1', saleId: 's1', productId: 'p1', productName: 'Riz parfumé', quantity: 1, unitPrice: 12500),
    ],
  );

  test('recherche vide : tout correspond', () => expect(matchesSaleQuery(sale, '  '), isTrue));

  test('recherche par client (nom ou téléphone)', () {
    expect(matchesSaleQuery(sale, 'awa'), isTrue);
    expect(matchesSaleQuery(sale, '77 123'), isTrue);
  });

  test("recherche par article", () => expect(matchesSaleQuery(sale, 'RIZ'), isTrue));

  test('recherche par montant, espaces ignorés', () {
    expect(matchesSaleQuery(sale, '12 500'), isTrue);
    expect(matchesSaleQuery(sale, '9000'), isFalse);
  });

  test('aucune correspondance', () => expect(matchesSaleQuery(sale, 'huile'), isFalse));
}
