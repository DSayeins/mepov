import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/credit.dart';
import 'package:mepov/cores/models/credit_data.dart';

// ─────────────────────────────────────────────
//  CREDIT REQUEST
//  Gestion des crédits en base de données
// ─────────────────────────────────────────────

class CreditRequest extends BaseRequest<Credit> {
  CreditRequest() : super(table: 'credits', fromMap: Credit.fromMap);

  // ───────────────────────────────────────────
  //  GET ALL CREDITS (avec données clients)
  // ───────────────────────────────────────────

  Future<List<CreditData>> getAllCredits() {
    return rawQueryAs(
      "SELECT customers.firstname, customers.lastname, customers.phone, sales.* "
      "FROM sales "
      "INNER JOIN customers ON customers.id = sales.customerId "
      "WHERE sales.type = 'crédit' "
      "ORDER BY date DESC, sales.remain DESC",
      CreditData.fromMap,
    );
  }

  // ───────────────────────────────────────────
  //  GET ONE CREDIT (avec données clients)
  // ───────────────────────────────────────────

  Future<CreditData?> getCreditData(int id) {
    return rawQueryOneAs(
      "SELECT customers.firstname, customers.lastname, customers.phone, sales.* "
      "FROM sales "
      "INNER JOIN customers ON customers.id = sales.customerId "
      "WHERE sales.id = $id",
      CreditData.fromMap,
    );
  }

  // ───────────────────────────────────────────
  //  CRÉDITS EN RETARD (> seuil jours)
  // ───────────────────────────────────────────

  Future<List<CreditData>> getOverdueCredits({int daysThreshold = 30}) {
    final cutoff = DateTime.now()
        .subtract(Duration(days: daysThreshold))
        .millisecondsSinceEpoch;

    return rawQueryAs(
      "SELECT customers.firstname, customers.lastname, customers.phone, sales.* "
      "FROM sales "
      "INNER JOIN customers ON customers.id = sales.customerId "
      "WHERE sales.type = 'crédit' AND sales.remain > 0 AND sales.date < $cutoff "
      "ORDER BY sales.date ASC",
      CreditData.fromMap,
    );
  }
}
