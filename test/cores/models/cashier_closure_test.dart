import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/payment_method.dart';

void main() {
  CashierClosure closure({ClosureReason? reason}) => CashierClosure(
    id: 'c1',
    number: 3,
    shopId: 's1',
    shopName: 'Boutique',
    periodStart: DateTime(2026, 11, 1, 8),
    periodEnd: DateTime(2026, 11, 2, 18),
    paymentsByMethod: const {PaymentMethod.cash: 1000, PaymentMethod.wave: 200},
    expense: 100,
    refund: 50,
    cashExpense: 100,
    cashRefund: 0,
    salesCount: 4,
    expensesCount: 1,
    expected: 900,
    counted: 850,
    gap: -50,
    reason: reason,
    comment: reason == null ? null : 'x',
    userId: 'u1',
    userName: 'Awa',
    createdAt: DateTime(2026, 11, 2, 18, 1),
  );

  group('CashierClosure', () {
    test('aller-retour toMap / fromMap sans motif', () {
      final c = closure();
      expect(CashierClosure.fromMap(c.toMap()), c);
    });

    test('aller-retour toMap / fromMap avec motif', () {
      final c = closure(reason: ClosureReason.lossOrTheft);
      final map = c.toMap();
      expect(map['reason'], 'loss_or_theft');
      expect(map['payments_by_method'], '{"cash":1000,"wave":200}');
      expect(CashierClosure.fromMap(map), c);
    });

    test('payment et net', () {
      final c = closure();
      expect(c.payment, 1200);
      expect(c.net, 1050);
    });
  });

  group('ClosureReason', () {
    test('fromDb inverse de toDb', () {
      for (final r in ClosureReason.values) {
        expect(ClosureReason.fromDb(r.toDb()), r);
      }
    });

    test('fromDb lève sur une valeur inconnue', () {
      expect(() => ClosureReason.fromDb('x'), throwsArgumentError);
    });
  });
}
