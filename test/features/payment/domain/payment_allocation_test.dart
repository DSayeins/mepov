import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/features/payment/domain/models/payment_allocation.dart';

void main() {
  const sales = [OutstandingSale('vente-1', 5000), OutstandingSale('vente-2', 3000)];

  test('solde les ventes les plus anciennes d\'abord', () {
    expect(allocatePayment(sales, 6000), const [
      PaymentAllocation(saleId: 'vente-1', amount: 5000, settles: true),
      PaymentAllocation(saleId: 'vente-2', amount: 1000, settles: false),
    ]);
  });

  test('un montant partiel ne touche que la première vente', () {
    expect(allocatePayment(sales, 2000), const [
      PaymentAllocation(saleId: 'vente-1', amount: 2000, settles: false),
    ]);
  });

  test('le montant exact solde toutes les ventes', () {
    expect(allocatePayment(sales, 8000).every((a) => a.settles), isTrue);
  });

  test('ignore les ventes sans reste dû', () {
    expect(allocatePayment(const [OutstandingSale('soldee', 0), ...sales], 1000), const [
      PaymentAllocation(saleId: 'vente-1', amount: 1000, settles: false),
    ]);
  });

  test('refuse un montant supérieur au reste dû', () {
    expect(() => allocatePayment(sales, 8001), throwsA(isA<OverpaymentException>()));
  });

  test('refuse un montant nul ou négatif', () {
    expect(() => allocatePayment(sales, 0), throwsArgumentError);
  });
}
