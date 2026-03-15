import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/refund_item.dart';

// ─────────────────────────────────────────────
//  REFUND ITEM REQUEST
//  Gestion des items de remboursement
// ─────────────────────────────────────────────

class RefundItemRequest extends BaseRequest<RefundItem> {
  RefundItemRequest() : super(table: 'refund_items', fromMap: RefundItem.fromMap);
}
