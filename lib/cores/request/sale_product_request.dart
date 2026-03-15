import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/product.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT REQUEST
// ─────────────────────────────────────────────

class SaleProductRequest extends BaseRequest<Product> {
  SaleProductRequest() : super(table: 'products', fromMap: Product.fromMap);

  /// Retourne tous les produits triés par nom.
  Future<List<Product>> getAllProducts() => getAll(order: 'name');

  /// Retourne un produit par son code-barres exact, ou null.
  Future<Product?> getByBarcode(String barcode) => getFirst(where: {'barcode': barcode});
}
