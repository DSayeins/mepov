import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

class PromotionLocalDatasource {
  const PromotionLocalDatasource(this._db);

  final Database _db;

  Future<List<Promotion>> getAll() async {
    final promoRows = await _db.query('promotions', orderBy: 'start_date DESC');
    final result = <Promotion>[];
    for (final row in promoRows) {
      result.add(await _hydrate(row));
    }
    return result;
  }

  Future<Promotion?> getActiveForProduct(String productId) async {
    final now = DateTime.now().toIso8601String();
    final rows = await _db.rawQuery('''
      SELECT DISTINCT p.id FROM promotions p
      INNER JOIN promotion_products pp ON pp.promotion_id = p.id
      WHERE pp.product_id = ? AND p.start_date <= ? AND p.end_date >= ?
      LIMIT 1
    ''', [productId, now, now]);
    if (rows.isEmpty) return null;
    final id = rows.first['id'] as String;
    final promoRows = await _db.query('promotions', where: 'id = ?', whereArgs: [id]);
    if (promoRows.isEmpty) return null;
    return _hydrate(promoRows.first);
  }

  Future<void> insert({
    required List<String> productIds,
    required List<String> productNames,
    required String type,
    required int value,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final id = const Uuid().v4();
    await _db.transaction((txn) async {
      await txn.insert('promotions', {
        'id':         id,
        'type':       type,
        'value':      value,
        'start_date': startDate.toIso8601String(),
        'end_date':   endDate.toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      });
      for (var i = 0; i < productIds.length; i++) {
        await txn.insert('promotion_products', {
          'promotion_id': id,
          'product_id':   productIds[i],
          'product_name': productNames[i],
        });
      }
    });
  }

  Future<void> delete(String id) async {
    await _db.transaction((txn) async {
      await txn.delete('promotion_products', where: 'promotion_id = ?', whereArgs: [id]);
      await txn.delete('promotions',         where: 'id = ?',           whereArgs: [id]);
    });
  }

  Future<Promotion> _hydrate(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final productRows = await _db.query(
      'promotion_products',
      where: 'promotion_id = ?',
      whereArgs: [id],
    );
    return Promotion(
      id:           id,
      productIds:   productRows.map((r) => r['product_id']   as String).toList(),
      productNames: productRows.map((r) => r['product_name'] as String).toList(),
      type:         row['type'] == 'percentage' ? DiscountType.percentage : DiscountType.fixed,
      value:        row['value'] as int,
      startDate:    DateTime.parse(row['start_date'] as String),
      endDate:      DateTime.parse(row['end_date']   as String),
      createdAt:    DateTime.parse(row['created_at'] as String),
    );
  }
}
