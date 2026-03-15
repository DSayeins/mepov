import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/transaction_history.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY REQUEST
//  Historique des transactions avec jointures
// ─────────────────────────────────────────────

class TransactionHistoryRequest extends BaseRequest<TransactionHistory> {
  TransactionHistoryRequest() : super(table: 'sales', fromMap: TransactionHistory.fromMap);

  static const _select =
      'SELECT sales.id, sales.type, sales.brut, sales.discount, sales.net, sales.remain, sales.status, sales.date, '
      '(sales.net - sales.remain) as paid, '
      'customers.firstname, customers.lastname, '
      'users.name as username '
      'FROM sales '
      'LEFT JOIN customers ON sales.customerId = customers.id '
      'LEFT JOIN users ON sales.userId = users.id '
      "WHERE sales.type IN ('vente', 'crédit') ";

  // ───────────────────────────────────────────
  //  GET ALL TRANSACTIONS (avec clients et users)
  // ───────────────────────────────────────────

  Future<List<TransactionHistory>> getAllTransactions() {
    return rawQuery('${_select}ORDER BY sales.id DESC');
  }

  // ───────────────────────────────────────────
  //  GET ONE TRANSACTION (avec clients et users)
  // ───────────────────────────────────────────

  Future<TransactionHistory?> getTransaction(int transactionId) {
    return rawQueryOne('${_select}AND sales.id = $transactionId');
  }
}
