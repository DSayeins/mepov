import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/expense_summary.dart';

// ─────────────────────────────────────────────
//  EXPENSE REQUEST
//  Gestion des dépenses en base de données
// ─────────────────────────────────────────────

class ExpenseRequest extends BaseRequest<Expense> {
  ExpenseRequest() : super(table: 'expenses', fromMap: Expense.fromMap);

  // ───────────────────────────────────────────
  //  GET BY ID
  // ───────────────────────────────────────────

  Future<Expense?> getById(int id) => getFirst(where: {'id': id});

  // ───────────────────────────────────────────
  //  GET ALL BY CASHIER
  // ───────────────────────────────────────────

  Future<List<Expense>> getByCashier(int cashierId) {
    return getAll(where: {'cashierId': cashierId}, order: 'id DESC');
  }

  // ───────────────────────────────────────────
  //  GET SUMMARY (grouped by description)
  // ───────────────────────────────────────────

  Future<List<ExpenseSummary>> getSummary() {
    return rawQueryAs(
      'SELECT description, SUM(amount) as amount '
      'FROM expenses '
      'GROUP BY description '
      'ORDER BY description',
      ExpenseSummary.fromMap,
    );
  }

  // ───────────────────────────────────────────
  //  GET ALL SINCE DATE
  // ───────────────────────────────────────────

  /// Retourne toutes les dépenses depuis [from] (pour les statistiques par période).
  Future<List<Expense>> getExpensesSince(DateTime from) {
    return rawQuery(
      'SELECT * FROM expenses WHERE `date` >= ${from.millisecondsSinceEpoch} ORDER BY id DESC',
    );
  }
}
