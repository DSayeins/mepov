import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/refundable_sale.dart';
import 'package:mepov/cores/models/sale.dart';

// ─────────────────────────────────────────────
//  SALE REQUEST
//  Gestion des ventes en base de données
// ─────────────────────────────────────────────

class SaleRequest extends BaseRequest<Sale> {
  SaleRequest() : super(table: 'sales', fromMap: Sale.fromMap);

  // ───────────────────────────────────────────
  //  GET ALL BY CASHIER
  // ───────────────────────────────────────────

  Future<List<Sale>> getByCashier(int cashierId) {
    return rawQuery(
      'SELECT sales.* FROM sales '
      'INNER JOIN payments ON payments.saleId = sales.id '
      'WHERE payments.cashierId = $cashierId',
    );
  }

  // ───────────────────────────────────────────
  //  GET CREDITS SALES
  // ───────────────────────────────────────────

  Future<List<Sale>> getCredits() => getAll(where: {'type': 'crédit'});

  // ───────────────────────────────────────────
  //  GET REFUNDABLE SALES
  //  Ventes + crédits avec infos client optionnelles
  // ───────────────────────────────────────────

  Future<List<RefundableSale>> getRefundableSales() {
    return rawQueryAs(
      "SELECT sales.id, sales.type, sales.net, sales.date, "
      "customers.firstname, customers.lastname "
      "FROM sales "
      "LEFT JOIN customers ON customers.id = sales.customerId "
      "WHERE sales.type IN ('vente', 'crédit') "
      "ORDER BY sales.date DESC "
      "LIMIT 100",
      RefundableSale.fromMap,
    );
  }

  // ───────────────────────────────────────────
  //  GET BEST SELLERS
  // ───────────────────────────────────────────

  Future<List<BestSeller>> getBestSellers() {
    return rawQueryAs(
      'SELECT products.name, products.description, SUM(sale_items.quantity) as quantity '
      'FROM products '
      'INNER JOIN sale_items ON sale_items.productId = products.id '
      'GROUP BY products.name, products.description '
      'ORDER BY quantity DESC '
      'LIMIT 10',
      BestSeller.fromMap,
    );
  }
}
