import 'package:mepov/cores/models/sale_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Panier en cours, conservé en base pour survivre à la fermeture de l'application.
/// `cart_items` : une ligne par article, dans l'ordre d'ajout ; `cart` : une seule ligne (remise globale).
class CartLocalDatasource {
  const CartLocalDatasource(this._db);

  final Database _db;

  Future<List<SaleItem>> getItems() async {
    final rows = await _db.query('cart_items', orderBy: 'position');
    return rows
        .map(
          (r) => SaleItem(
            id: '',
            saleId: '',
            productId: r['product_id'] as String,
            productName: r['product_name'] as String,
            quantity: r['quantity'] as int,
            unitPrice: r['unit_price'] as int,
            reduction: r['reduction'] as int,
            hasPromotion: r['has_promotion'] == 1,
          ),
        )
        .toList();
  }

  /// Ajoute [item] en fin de panier ; sans effet s'il y est déjà.
  Future<void> add(SaleItem item) async {
    await _db.rawInsert(
      '''
      INSERT OR IGNORE INTO cart_items (product_id, product_name, quantity, unit_price, reduction, has_promotion, position)
      VALUES (?, ?, ?, ?, ?, ?, (SELECT COALESCE(MAX(position), 0) + 1 FROM cart_items))
      ''',
      [item.productId, item.productName, item.quantity, item.unitPrice, item.reduction, item.hasPromotion ? 1 : 0],
    );
  }

  Future<void> remove(String productId) =>
      _db.delete('cart_items', where: 'product_id = ?', whereArgs: [productId]);

  Future<void> updateQuantity(String productId, int quantity) =>
      _db.update('cart_items', {'quantity': quantity}, where: 'product_id = ?', whereArgs: [productId]);

  Future<void> updateReduction(String productId, int reduction) =>
      _db.update('cart_items', {'reduction': reduction}, where: 'product_id = ?', whereArgs: [productId]);

  Future<int> getDiscount() async {
    final rows = await _db.query('cart', columns: ['discount'], where: 'id = 1');
    return rows.isEmpty ? 0 : rows.single['discount'] as int;
  }

  Future<void> setDiscount(int discount) =>
      _db.insert('cart', {'id': 1, 'discount': discount}, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Vide le panier et remet la remise globale à zéro.
  Future<void> clear() async {
    await _db.transaction((txn) async {
      await txn.delete('cart_items');
      await txn.delete('cart');
    });
  }
}
