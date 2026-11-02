import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('fr_FR'));

  test('le ticket est un PDF', () async {
    final sale = Sale(
      id: 'a1b2c3d4-0000-0000-0000-000000000000',
      type: SaleType.sale,
      status: SaleStatus.completed,
      total: 8500,
      createdAt: DateTime(2026, 11, 2, 10, 30),
      paymentMethod: PaymentMethod.cash,
      items: const [
        SaleItem(id: 'i1', saleId: 's', productId: 'p1', productName: 'Riz 5 kg', quantity: 2, unitPrice: 4500,
            reduction: 500),
      ],
    );

    final bytes = await SaleTicketService(ShopService()..setShop('1', 'Boutique Plateau')).build(sale);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
