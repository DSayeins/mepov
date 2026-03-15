import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/purchase_order_item.dart';

class PurchaseOrderItemRequest extends BaseRequest<PurchaseOrderItem> {
  PurchaseOrderItemRequest() : super(table: 'purchase_order_items', fromMap: PurchaseOrderItem.fromMap);

  Future<List<PurchaseOrderItem>> getByOrder(int purchaseOrderId) async {
    return getAll(where: {'purchaseOrderId': purchaseOrderId}, order: 'id ASC');
  }

  Future<void> deleteByOrder(int purchaseOrderId) async {
    await deleteWhere({'purchaseOrderId': purchaseOrderId});
  }
}
