import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/sale_product_request.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT CONTROLLER
//  Gestion des produits pour la vente
// ─────────────────────────────────────────────

class SaleProductController {
  final _productRequest = SaleProductRequest();

  // ───────────────────────────────────────────
  //  RÉCUPÉRATION DES PRODUITS
  // ───────────────────────────────────────────

  /// Retourne tous les produits disponibles à la vente
  Future<List<Product>> getAll() async {
    return await _productRequest.getAllProducts();
  }

  /// Retourne un produit par son ID
  Future<Product?> getById(int id) async {
    try {
      return await _productRequest.getOne(id);
    } catch (_) {
      return null;
    }
  }

  // ───────────────────────────────────────────
  //  RECHERCHE ET FILTRES
  // ───────────────────────────────────────────

  /// Retourne un produit par son code-barres exact, ou null.
  Future<Product?> getByBarcode(String barcode) async {
    return await _productRequest.getByBarcode(barcode);
  }

  /// Recherche des produits par nom ou barcode
  Future<List<Product>> search(String query) async {
    final products = await getAll();
    final searchQuery = query.toLowerCase();

    return products
        .where((p) =>
            p.name.toLowerCase().contains(searchQuery) ||
            p.barcode.toLowerCase().contains(searchQuery))
        .toList();
  }

  /// Filtre les produits disponibles en stock
  Future<List<Product>> getAvailable() async {
    final products = await getAll();
    return products.where((p) => p.quantity > 0).toList();
  }

  /// Filtre les produits en rupture de stock
  Future<List<Product>> getOutOfStock() async {
    final products = await getAll();
    return products.where((p) => p.quantity <= 0).toList();
  }

  /// Filtre les produits avec stock faible
  Future<List<Product>> getLowStock() async {
    final products = await getAll();
    return products.where((p) => p.quantity > 0 && p.quantity <= p.alert).toList();
  }

  // ───────────────────────────────────────────
  //  STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le nombre total de produits
  Future<int> getCount() async {
    final products = await getAll();
    return products.length;
  }

  /// Retourne le nombre de produits disponibles
  Future<int> getAvailableCount() async {
    final products = await getAvailable();
    return products.length;
  }

  /// Retourne le nombre de produits en rupture
  Future<int> getOutOfStockCount() async {
    final products = await getOutOfStock();
    return products.length;
  }

  /// Retourne la valeur totale du stock
  Future<int> getTotalStockValue() async {
    final products = await getAll();
    return products.fold<int>(0, (sum, p) => sum + (p.price * p.quantity));
  }
}
