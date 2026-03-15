import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/refund.dart';

// ─────────────────────────────────────────────
//  REFUND REQUEST
//  Gestion des remboursements en base de données
// ─────────────────────────────────────────────

class RefundRequest extends BaseRequest<Refund> {
  RefundRequest() : super(table: 'refunds', fromMap: Refund.fromMap);

  // ───────────────────────────────────────────
  //  GET ALL BY CASHIER
  // ───────────────────────────────────────────

  Future<List<Refund>> getByCashier(int cashierId) {
    return getAll(where: {'cashierId': cashierId});
  }
}
