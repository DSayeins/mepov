import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';

void main() {
  group('CashierEntry.combine', () {
    test('additionne les montants et les modes de paiement', () {
      final a = CashierEntry(
        id: 'a',
        createdAt: DateTime(2026, 11, 1),
        paymentsByMethod: const {PaymentMethod.cash: 1000},
        expense: 100,
        cashExpense: 100,
      );
      final b = CashierEntry(
        id: 'b',
        createdAt: DateTime(2026, 11, 2),
        paymentsByMethod: const {PaymentMethod.cash: 500, PaymentMethod.wave: 200},
        expense: 50,
        refund: 20,
        cashExpense: 50,
        cashRefund: 20,
      );

      final r = CashierEntry.combine(id: 'p', createdAt: DateTime(2026, 11, 3), days: [a, b]);

      expect(r.id, 'p');
      expect(r.createdAt, DateTime(2026, 11, 3));
      expect(r.paymentsByMethod, {PaymentMethod.cash: 1500, PaymentMethod.wave: 200});
      expect(r.expense, 150);
      expect(r.refund, 20);
      expect(r.cashExpense, 150);
      expect(r.cashRefund, 20);
      expect(r.cashBalance, 1330);
      expect(r.net, 1700 - 150 - 20);
    });

    test('concatène les listes', () {
      final r = CashierEntry.combine(
        id: 'p',
        createdAt: DateTime(2026, 11, 3),
        days: [
          CashierEntry(id: 'a', createdAt: DateTime(2026, 11, 1)),
          CashierEntry(id: 'b', createdAt: DateTime(2026, 11, 2)),
        ],
      );
      expect(r.saleItems, <Sale>[]);
      expect(r.expenseItems, <Expense>[]);
      expect(r.refundItems, <Sale>[]);
      expect(r.paymentsByMethod, isEmpty);
    });
  });
}
