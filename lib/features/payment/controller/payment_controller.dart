import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/transaction_request.dart';

class PaymentController {
  Future<List<Payment>> getAll(int id) async {
    return await PaymentRequest.getAllByTransaction(id);
  }

  Future<void> store(Payment payment) async {
    final cashier = await CashierRequest.getLast();

    await CashierRequest.update(
      cashier.copyWith(amount: cashier.amount + payment.amount),
    );

    await PaymentRequest.store(payment.copyWith(cashierId: cashier.id));
  }

  Future<void> updateTransaction(int id) async {
    final transaction = await TransactionRequest.getOne(id);
    await TransactionRequest.update(transaction.copyWith(status: 'valider'));
  }
}
