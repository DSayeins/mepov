import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/cashier_summary.dart';
import 'package:mepov/cores/models/payment_method.dart';

void main() {
  test('sans journée : tout est à zéro', () {
    final summary = CashierSummary.fromEntries(const []);
    expect(summary, const CashierSummary());
    expect(summary.net, 0);
  });

  test('additionne les journées de la période', () {
    final summary = CashierSummary.fromEntries([
      CashierEntry(
        id: '2026-10-01',
        createdAt: DateTime(2026, 10, 1),
        paymentsByMethod: const {PaymentMethod.cash: 10000, PaymentMethod.wave: 5000},
        expense: 2000,
        refund: 1000,
        cashExpense: 2000,
        cashRefund: 1000,
      ),
      CashierEntry(
        id: '2026-10-02',
        createdAt: DateTime(2026, 10, 2),
        paymentsByMethod: const {PaymentMethod.card: 3000},
        expense: 500,
      ),
    ]);

    expect(summary.payment, 18000);
    expect(summary.expense, 2500);
    expect(summary.refund, 1000);
    expect(summary.net, 14500);
    // Espèces : 10 000 encaissés − 2 000 de dépense et 1 000 remboursés en espèces
    // (la dépense de 500 du 2 octobre n'est pas payée en espèces).
    expect(summary.cashBalance, 7000);
  });
}
