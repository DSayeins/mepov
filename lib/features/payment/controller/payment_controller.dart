import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/transaction_history_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

class PaymentController {
  Future<List<Payment>> getAll(int id) async {
    return await PaymentRequest.getAllBySale(id);
  }

  Future<TransactionHistory> getTransaction(int transactionId) async {
    return await TransactionHistoryRequest.getOne(transactionId);
  }

  Future<void> store(Payment payment) async {
    final cashier = await CashierRequest.getLast();

    await CashierRequest.update(
      cashier.copyWith(payment: cashier.payment + payment.amount, total: cashier.total + payment.amount),
    );

    await PaymentRequest.store(payment);
  }

  Future<void> updateTransaction(int id) async {
    final transaction = await SaleRequest.getOne(id);
    await SaleRequest.update(transaction.copyWith(status: 'valider'));
  }
}
