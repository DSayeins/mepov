import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/product.dart';

// ─────────────────────────────────────────────
//  PRODUCT REQUEST
// ─────────────────────────────────────────────

class ProductRequest extends BaseRequest<Product> {
  ProductRequest() : super(table: 'products', fromMap: Product.fromMap);

  // ─────────────────────────────────────────────
  //  GET LOW STOCK
  // ─────────────────────────────────────────────

  /// Retourne les produits dont la quantité est inférieure ou égale au seuil
  /// d'alerte + [margin].
  ///
  /// [margin] permet d'anticiper les ruptures avant d'atteindre le seuil réel.
  /// Défaut à 0 → retourne uniquement les produits en alerte stricte.
  Future<List<Product>> getLowStock({int margin = 0}) async {
    return rawQuery('SELECT * FROM `$table` WHERE `quantity` <= `alert` + $margin');
  }

  // ─────────────────────────────────────────────
  //  GET BY NAME
  // ─────────────────────────────────────────────

  /// Retourne un produit par son nom, ou `null` si introuvable.
  Future<Product?> getByName(String name) async {
    return getFirst(where: {'name': name});
  }

  // ─────────────────────────────────────────────
  //  GET SAME
  // ─────────────────────────────────────────────

  /// Retourne un produit identique (nom + description + barcode), ou `null`.
  Future<Product?> getSame(Product product) async {
    return getFirst(where: {'name': product.name, 'description': product.description, 'barcode': product.barcode});
  }
}
