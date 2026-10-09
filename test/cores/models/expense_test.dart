import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment_method.dart';

void main() {
  final row = {'id': 'd1', 'amount': 2000, 'category': 'Transport', 'created_at': '2026-10-01T09:00:00'};

  test('sans mode de paiement enregistré : espèces', () {
    expect(Expense.fromMap(row).paymentMethod, PaymentMethod.cash);
  });

  test('lit et écrit le mode de paiement', () {
    final expense = Expense.fromMap({...row, 'payment_method': 'wave'});
    expect(expense.paymentMethod, PaymentMethod.wave);
    expect(expense.toMap()['payment_method'], 'wave');
    expect(expense.copyWith(paymentMethod: PaymentMethod.card).paymentMethod, PaymentMethod.card);
  });
}
