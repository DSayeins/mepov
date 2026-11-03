import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Un produit supprimé reste en base avec `deleted_at` (synchronisé) ; il est exclu de toutes les
/// lectures de ce datasource.
class ProductLocalDatasource {
  const ProductLocalDatasource(this._db);

  final Database _db;

  Future<List<Product>> getAll() async {
    final rows = await _db.query('products', where: 'deleted_at IS NULL');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> getById(String id) async {
    final rows = await _db.query('products', where: 'id = ? AND deleted_at IS NULL', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> create(Product product) async {
    await _db.insert('products', {...product.toMap(), 'id': product.id}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Retourne le premier produit dont le nom correspond (insensible à la casse)
  /// ou dont le code-barres correspond, en excluant [excludeId] si fourni.
  /// Retourne `null` si aucun doublon n'est trouvé.
  Future<Product?> findSimilar({required String name, String? barcode, String? excludeId}) async {
    final conditions = StringBuffer('LOWER(name) = ?');
    final args = <dynamic>[name.toLowerCase()];

    if (barcode != null) {
      conditions.write(' OR barcode = ?');
      args.add(barcode);
    }
    if (excludeId != null) {
      final rows = await _db.rawQuery(
        'SELECT * FROM products WHERE (${conditions.toString()}) AND id != ? AND deleted_at IS NULL LIMIT 1',
        [...args, excludeId],
      );
      if (rows.isEmpty) return null;
      return Product.fromMap(rows.first);
    }

    final rows = await _db.query(
      'products',
      where: '(${conditions.toString()}) AND deleted_at IS NULL',
      whereArgs: args,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> update(Product product) async {
    await _db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  }

  Future<bool> hasMovements(String id) async {
    final rows = await _db.rawQuery(
      'SELECT 1 FROM movements WHERE product_id = ? LIMIT 1',
      [id],
    );
    return rows.isNotEmpty;
  }

  /// Suppression logique : la ligne reste, pour être synchronisée avec son `deleted_at`.
  Future<void> delete(String id) async {
    await _db.update(
      'products',
      {'deleted_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Produits les plus ou moins vendus, triés par quantité nette vendue (ventes et crédits, moins les
  /// remboursements). Part des articles : les moins vendus comprennent ceux qui n'ont jamais été
  /// vendus (0), les plus vendus seulement ceux dont la quantité nette est positive. Seules comptent
  /// les ventes de la période [from] (inclus) – [to] (exclu) ; sans borne, tout l'historique.
  Future<List<ProductSalesStat>> getSalesByProduct({
    DateTime? from,
    DateTime? to,
    bool ascending = false,
    int limit = 5,
  }) async {
    final order = ascending ? 'ASC' : 'DESC';
    final period = [if (from != null) 'AND s.created_at >= ?', if (to != null) 'AND s.created_at < ?'].join(' ');
    final rows = await _db.rawQuery('''
      SELECT p.id AS product_id, p.name AS product_name,
             COALESCE(SUM(CASE
               WHEN s.type = 'refund' THEN -si.quantity
               WHEN s.id IS NOT NULL THEN si.quantity
             END), 0) AS quantity_sold
      FROM products p
      LEFT JOIN sale_items si ON si.product_id = p.id
      LEFT JOIN sales s ON s.id = si.sale_id $period
      WHERE p.deleted_at IS NULL
      GROUP BY p.id
      ${ascending ? '' : 'HAVING quantity_sold > 0'}
      ORDER BY quantity_sold $order, p.name
      LIMIT ?
    ''', [?from?.toIso8601String(), ?to?.toIso8601String(), limit]);
    return rows.map(ProductSalesStat.fromMap).toList();
  }

  /// Produits avec un stock > 0, créés avant les [days] derniers jours (un article récent n'a pas encore
  /// eu le temps de bouger), et moins de [maxMovements] mouvements sur ces jours. La limite est calculée
  /// en heure locale, comme les dates enregistrées ([now] : instant de référence, pour les tests).
  Future<List<Product>> getLowMovementProducts({
    int days = ProductStats.lowMovementDays,
    int maxMovements = ProductStats.lowMovementMaxMovements,
    DateTime? now,
  }) async {
    final since = (now ?? DateTime.now()).subtract(Duration(days: days)).toIso8601String();
    final rows = await _db.rawQuery('''
      SELECT p.*, COUNT(m.id) AS move_count
      FROM products p
      LEFT JOIN movements m
        ON m.product_id = p.id
        AND m.created_at >= ?
      WHERE p.quantity > 0 AND p.deleted_at IS NULL AND p.created_at < ?
      GROUP BY p.id
      HAVING COUNT(m.id) < ?
      ORDER BY move_count ASC, p.name
    ''', [since, since, maxMovements]);
    return rows.map(Product.fromMap).toList();
  }
}
