import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/purchase_order.dart';

class PurchaseOrderRequest extends BaseRequest<PurchaseOrder> {
  PurchaseOrderRequest() : super(table: 'purchase_orders', fromMap: PurchaseOrder.fromMap);

  Future<List<PurchaseOrder>> getBySupplier(int supplierId) async {
    return getAll(where: {'supplierId': supplierId}, order: 'date DESC');
  }

  Future<List<PurchaseOrder>> getPending() async {
    return getAll(where: {'status': 0}, order: 'date DESC');
  }
}
