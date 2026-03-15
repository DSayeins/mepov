import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/models/refundable_sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/request/sale_item_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:mepov/features/sale/home/controller/sale_controller.dart';

// ─────────────────────────────────────────────
//  REFUND CONTROLLER
//  Flux dédié remboursement (sans panier)
// ─────────────────────────────────────────────

class RefundController {
  final _saleRequest = SaleRequest();
  final _saleItemRequest = SaleItemRequest();
  final _saleController = SaleController();

  /// Ventes et crédits remboursables (100 dernières)
  Future<List<RefundableSale>> getRefundableSales() {
    return _saleRequest.getRefundableSales();
  }

  /// Articles d'une vente donnée
  Future<List<SaleItem>> getSaleItems(int saleId) {
    return _saleItemRequest.getSaleItemsForRefund(saleId);
  }

  /// Enregistre le remboursement
  Future<void> storeRefund(List<CartData> items, RefundData data) {
    return _saleController.storeRefund(items, data);
  }
}
