import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/payment/domain/models/payment_allocation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

class PaymentLocalDatasource {
  const PaymentLocalDatasource(this._db);

  final Database _db;

  /// Règle [amount] sur les ventes à crédit en attente de [clientId], les plus anciennes d'abord.
  /// Tout est écrit dans une seule transaction, à partir du reste dû relu en base :
  /// un échec n'enregistre rien. Lève [OverpaymentException] si [amount] dépasse le reste dû.
  Future<void> payCredit({
    required String clientId,
    required int amount,
    required PaymentMethod method,
    required DateTime at,
  }) async {
    await _db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT s.id,
               s.total - COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.sale_id = s.id), 0) AS remaining
        FROM sales s
        WHERE s.client_id = ? AND s.status = ?
        ORDER BY s.created_at ASC
        ''',
        [clientId, SaleStatus.deferred.toDb()],
      );
      final sales = rows.map((r) => OutstandingSale(r['id'] as String, (r['remaining'] as num).toInt())).toList();

      for (final allocation in allocatePayment(sales, amount)) {
        await txn.insert('payments', {
          'id': const Uuid().v4(),
          'sale_id': allocation.saleId,
          'amount': allocation.amount,
          'payment_method': method.toDb(),
          'created_at': at.toIso8601String(),
        });
        if (allocation.settles) {
          await txn.update(
            'sales',
            {'status': SaleStatus.completed.toDb()},
            where: 'id = ?',
            whereArgs: [allocation.saleId],
          );
        }
      }
    });
  }
}
