import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/cores/request/transaction_history_request.dart';

class TransactionHistoryController {
  Future<List<TransactionHistory>> getAll() async {
    return await TransactionHistoryRequest.getAll();
  }

  Future<List<TransactionHistory>> searchByType(String? value) async {
    final transactions = await TransactionHistoryRequest.getAll();

    return transactions
        .where((transaction) => transaction.type.contains(value ?? ''))
        .toList();
  }

  Future<List<TransactionHistory>> searchByDate(DateTime? value) async {
    final transactions = await TransactionHistoryRequest.getAll();

    if (value != null) {
      return transactions
          .where((transaction) => transaction.date.isAtSameMomentAs(value))
          .toList();
    }

    return transactions;
  }
}
