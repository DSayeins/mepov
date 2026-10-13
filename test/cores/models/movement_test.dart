import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/movement.dart';

void main() {
  final row = {
    'id': 'm1', 'product_id': 'p1', 'type': 'stock_out', 'quantity': 2, 'created_at': '2026-10-13T09:00:00',
  };

  test('source lue et écrite ; manuelle par défaut', () {
    expect(Movement.fromMap(row).source, MovementSource.manual);

    final sale = Movement.fromMap({...row, 'source': 'sale'});
    expect(sale.source, MovementSource.sale);
    expect(sale.toMap()['source'], 'sale');
    expect(sale.isManual, isFalse);
  });

  test('source inconnue (base plus récente) : traitée comme automatique, donc non modifiable', () {
    expect(Movement.fromMap({...row, 'source': 'inventaire'}).isManual, isFalse);
  });
}
