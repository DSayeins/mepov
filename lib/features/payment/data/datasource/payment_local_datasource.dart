import 'package:mepov/cores/models/payment.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class PaymentLocalDatasource {
  const PaymentLocalDatasource(this._db);

  final Database _db;

  Future<void> create(Payment payment) async {
    await _db.insert('payments', {
      'id': payment.id,
      'sale_id': payment.saleId,
      'amount': payment.amount,
      'payment_method': payment.paymentMethod.toDb(),
      'created_at': payment.createdAt.toIso8601String(),
    });

    await _markCompletedIfSolde(payment.saleId);
  }

  Future<void> _markCompletedIfSolde(String saleId) async {
    final saleRows = await _db.query('sales', columns: ['total'], where: 'id = ?', whereArgs: [saleId], limit: 1);
    if (saleRows.isEmpty) return;
    final total = saleRows.first['total'] as int;

    final sumRows = await _db.rawQuery('SELECT COALESCE(SUM(amount), 0) AS paid FROM payments WHERE sale_id = ?', [saleId]);
    final paid = (sumRows.first['paid'] as num).toInt();

    if (paid >= total) {
      await _db.update('sales', {'status': 'completed'}, where: 'id = ?', whereArgs: [saleId]);
    }
  }
}
