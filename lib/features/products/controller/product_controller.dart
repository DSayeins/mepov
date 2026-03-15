import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/product_request.dart';

// ─────────────────────────────────────────────
//  PRODUCT CONTROLLER
//  Gestion des produits et exports
// ─────────────────────────────────────────────

/// Marge par défaut (en unités) au-dessus du seuil d'alerte
/// pour considérer un produit en stock faible.
const _kLowStockMargin = 10;

class ProductController {
  final _productRequest = ProductRequest();

  // Cache local
  List<Product>? _cachedProducts;
  DateTime? _cacheTimestamp;
  static const _cacheDuration = Duration(minutes: 5);

  // ─── Tri : map const au lieu de switch/break ───
  static final _comparators = <String, Comparable Function(Product)>{
    'name': (p) => p.name,
    'price': (p) => p.price,
    'quantity': (p) => p.quantity,
    'date': (p) => p.date,
  };

  // ───────────────────────────────────────────
  //  CRUD
  // ───────────────────────────────────────────

  /// Retourne tous les produits (avec cache).
  Future<List<Product>> getAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _isCacheValid()) {
      return _cachedProducts!;
    }

    _cachedProducts = await _productRequest.getAll();
    debugPrint('Products loaded: ${_cachedProducts!.length} items');
    _cacheTimestamp = DateTime.now();
    // ✅ List.unmodifiable — le cache ne doit pas être muté par les appelants
    return List.unmodifiable(_cachedProducts!);
  }

  /// Retourne un produit par son ID, ou `null` si introuvable.
  Future<Product?> getById(int id) async {
    // ✅ getFirst au lieu de getOne + try/catch qui swallowait toutes les erreurs
    return _productRequest.getFirst(where: {'id': id});
  }

  /// Ajoute un nouveau produit.
  Future<void> store(Product product) async {
    await _validateProduct(product);
    final productWithDate = product.copyWith(date: DateTime.now());
    await _productRequest.store(productWithDate.toMap());
    _invalidateCache();
  }

  /// Met à jour un produit existant.
  Future<void> update(Product product) async {
    await _validateProduct(product, isUpdate: true);
    await _productRequest.update(product.id, product.toMap());
    _invalidateCache();
  }

  /// Supprime un produit.
  Future<void> delete(int id) async {
    final product = await getById(id);
    if (product == null) {
      throw CustomException(message: AppText.productNotFound);
    }
    await _productRequest.delete(id);
    _invalidateCache();
  }

  // ───────────────────────────────────────────
  //  RECHERCHE ET FILTRES
  // ───────────────────────────────────────────

  /// Recherche des produits par nom (filtre côté client sur le cache).
  Future<List<Product>> searchByName(String query) async {
    final products = await getAll();
    if (query.isEmpty) return products;
    final lowerQuery = query.toLowerCase();
    return products.where((p) => p.name.toLowerCase().contains(lowerQuery)).toList();
  }

  /// Recherche par code-barres.
  /// ✅ firstOrNull au lieu de try/catch sur firstWhere
  Future<Product?> searchByBarcode(String barcode) async {
    final products = await getAll();
    return products.firstWhereOrNull((p) => p.barcode == barcode);
  }

  /// Retourne les produits dont le stock est inférieur ou égal à
  /// `alert + margin`. Cohérent avec [ProductRequest.getLowStock].
  Future<List<Product>> getLowStockProducts({int margin = _kLowStockMargin}) async {
    final products = await getAll();
    return products.where((p) => p.quantity <= p.alert + margin).toList();
  }

  /// Retourne les produits en alerte stricte (quantity <= alert).
  Future<List<Product>> getOutOfStockProducts() async {
    return _productRequest.getLowStock(margin: 0);
  }

  /// Trie les produits par champ.
  /// [field] : `'name'` | `'price'` | `'quantity'` | `'date'`
  Future<List<Product>> getSortedProducts({String field = 'name', bool ascending = true}) async {
    final products = List<Product>.from(await getAll());
    _sortProducts(products, field, ascending);
    return products;
  }

  // ───────────────────────────────────────────
  //  GESTION DES STOCKS
  // ───────────────────────────────────────────

  /// Incrémente (ou décrémente si négatif) le stock d'un produit.
  Future<void> updateStock(int productId, int quantity) async {
    final product = await getById(productId);
    if (product == null) {
      throw CustomException(message: AppText.productNotFound);
    }

    final newQuantity = product.quantity + quantity;
    if (newQuantity < 0) {
      throw CustomException(message: 'Stock insuffisant');
    }

    // ✅ Appel direct à la requête — évite _validateProduct inutile
    //    (on ne change que la quantité, pas le nom/barcode)
    await _productRequest.update(productId, {'quantity': newQuantity});
    _invalidateCache();
  }

  /// Retourne `true` si le produit peut être vendu en quantité [quantity].
  Future<bool> canSell(int productId, int quantity) async {
    final product = await getById(productId);
    return product != null && product.quantity >= quantity;
  }

  /// Retourne les alertes stock groupées.
  Future<Map<String, List<Product>>> getStockAlerts() async {
    final products = await getAll();
    final outOfStock = <Product>[];
    final lowStock = <Product>[];

    for (final product in products) {
      if (product.quantity <= product.alert) {
        outOfStock.add(product);
      } else if (product.quantity <= product.alert + _kLowStockMargin) {
        lowStock.add(product);
      }
    }

    return {'outOfStock': outOfStock, 'lowStock': lowStock};
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  /// Exporte la liste des produits vers Excel.
  Future<String> exportProducts(List<Product> products) async {
    return ExcelExporter.export(
      filename: 'Liste des produits',
      sheetName: 'Produits',
      headers: ['', 'Nom', 'Description', 'Code-barres', 'Quantité', 'Prix', 'Alerte', 'Date'],
      rows: [
        for (var i = 0; i < products.length; i++)
          [
            i + 1,
            products[i].name,
            products[i].description,
            products[i].barcode,
            products[i].quantity,
            products[i].price,
            products[i].alert,
            products[i].date,
          ],
      ],
    );
  }

  /// Exporte les produits en rupture de stock.
  Future<String> exportOutOfStock(List<Product> products) async {
    return ExcelExporter.export(
      filename: 'Produits en rupture',
      sheetName: 'Ruptures',
      headers: ['', 'Nom', 'Quantité', 'Seuil d\'alerte', 'Date'],
      rows: [
        for (var i = 0; i < products.length; i++)
          [i + 1, products[i].name, products[i].quantity, products[i].alert, products[i].date],
      ],
    );
  }

  /// Exporte les produits à stock faible.
  Future<String> exportLowStock(List<Product> products) async {
    return ExcelExporter.export(
      filename: 'Stock faible',
      sheetName: 'Alertes',
      headers: ['', 'Nom', 'Quantité', 'Seuil', 'Date'],
      rows: [
        for (var i = 0; i < products.length; i++)
          [i + 1, products[i].name, products[i].quantity, products[i].alert, products[i].date],
      ],
    );
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  bool _isCacheValid() {
    if (_cachedProducts == null || _cacheTimestamp == null) return false;
    return DateTime.now().difference(_cacheTimestamp!) < _cacheDuration;
  }

  void _invalidateCache() {
    _cachedProducts = null;
    _cacheTimestamp = null;
  }

  Future<void> _validateProduct(Product product, {bool isUpdate = false}) async {
    final existing = await _productRequest.getSame(product);
    if (existing != null && (!isUpdate || existing.id != product.id)) {
      throw CustomException(message: AppText.productExist);
    }

    if (product.barcode.isNotEmpty) {
      final byBarcode = await searchByBarcode(product.barcode);
      if (byBarcode != null && (!isUpdate || byBarcode.id != product.id)) {
        throw CustomException(message: 'Ce code-barres existe déjà');
      }
    }
  }

  /// ✅ Map const au lieu de switch/break
  void _sortProducts(List<Product> products, String field, bool ascending) {
    final key = _comparators[field] ?? _comparators['name']!;
    products.sort((a, b) {
      final cmp = key(a).compareTo(key(b));
      return ascending ? cmp : -cmp;
    });
  }
}
