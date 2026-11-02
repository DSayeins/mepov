import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/cashier/data/service/ticket_z_service.dart';

CashierClosure _closure({ClosureReason? reason, String? comment, int gap = 0}) => CashierClosure(
  id: 'c1',
  number: 12,
  shopId: 's1',
  shopName: 'Boutique Plateau',
  periodStart: DateTime(2026, 11, 1, 8),
  periodEnd: DateTime(2026, 11, 2, 18),
  paymentsByMethod: const {PaymentMethod.cash: 120000, PaymentMethod.wave: 45000},
  expense: 15000,
  refund: 5000,
  cashExpense: 10000,
  cashRefund: 5000,
  salesCount: 34,
  expensesCount: 3,
  expected: 105000,
  counted: 105000 + gap,
  gap: gap,
  reason: reason,
  comment: comment,
  userId: '7',
  userName: 'Awa',
  createdAt: DateTime(2026, 11, 2, 18, 5),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('fr_FR'));

  test('le ticket Z avec motif et commentaire est un PDF', () async {
    final bytes = await const TicketZService().build(
      _closure(reason: ClosureReason.lossOrTheft, comment: 'Billet de 10 000 manquant', gap: -10000),
    );

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('le ticket Z sans motif ni commentaire est un PDF', () async {
    final bytes = await const TicketZService().build(_closure());

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
