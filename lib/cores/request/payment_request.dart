import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_sumary.dart';

// ─────────────────────────────────────────────
//  PAYMENT REQUEST
//  Gestion des paiements en base de données
// ─────────────────────────────────────────────

class PaymentRequest extends BaseRequest<Payment> {
  PaymentRequest() : super(table: 'payments', fromMap: Payment.fromMap);

  // ───────────────────────────────────────────
  //  GET ALL BY CASHIER
  // ───────────────────────────────────────────

  Future<List<Payment>> getByCashier(int cashierId) {
    return getAll(where: {'cashierId': cashierId}, order: 'id DESC');
  }

  // ───────────────────────────────────────────
  //  GET ALL BY SALE
  // ───────────────────────────────────────────

  Future<List<Payment>> getBySale(int saleId) {
    return getAll(where: {'saleId': saleId}, order: 'id DESC');
  }

  // ───────────────────────────────────────────
  //  GET PAYMENT SUMMARY BY CASHIER
  // ───────────────────────────────────────────

  Future<List<PaymentSummary>> getPaymentSummary(int cashierId) {
    return rawQueryAs(
      'SELECT method, SUM(amount) as amount '
      'FROM payments '
      'WHERE cashierId = $cashierId '
      'GROUP BY method '
      'ORDER BY method',
      PaymentSummary.fromMap,
    );
  }
}
