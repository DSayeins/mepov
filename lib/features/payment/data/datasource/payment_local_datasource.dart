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
  }
}
