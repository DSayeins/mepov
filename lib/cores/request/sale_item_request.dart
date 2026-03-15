import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/sale_item.dart';

// ─────────────────────────────────────────────
//  SALE ITEM REQUEST
//  Gestion des items de vente
// ─────────────────────────────────────────────

class SaleItemRequest extends BaseRequest<SaleItem> {
  SaleItemRequest() : super(table: 'sale_items', fromMap: SaleItem.fromMap);

  // ───────────────────────────────────────────
  //  GET ALL BY SALE
  // ───────────────────────────────────────────

  Future<List<SaleItem>> getBySale(int saleId) {
    return rawQuery(
      'SELECT products.name, products.price, sale_items.* '
      'FROM sale_items '
      'INNER JOIN products ON sale_items.productId = products.id '
      'WHERE sale_items.saleId = $saleId '
      'ORDER BY id DESC',
    );
  }

  // ───────────────────────────────────────────
  //  GET BY SALE (sans placeholder ?)
  //  Utilisé pour le flux remboursement
  // ───────────────────────────────────────────

  Future<List<SaleItem>> getSaleItemsForRefund(int saleId) async {
    final all = await rawQueryAs(
      'SELECT products.name, products.price, sale_items.*, '
      'COALESCE(('
        'SELECT SUM(ri.quantity) FROM refund_items ri '
        'INNER JOIN refunds r ON r.id = ri.refundId '
        'WHERE r.saleId = sale_items.saleId AND ri.productId = sale_items.productId'
      '), 0) AS already_refunded '
      'FROM sale_items '
      'INNER JOIN products ON sale_items.productId = products.id '
      'WHERE sale_items.saleId = $saleId '
      'ORDER BY sale_items.id DESC',
      SaleItem.fromMap,
    );
    // Ne retourner que les articles avec une quantité encore remboursable
    return all.where((item) => item.remainingQty > 0).toList();
  }
}
