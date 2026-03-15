import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:mepov/cores/request/transaction_history_request.dart';

// ─────────────────────────────────────────────
//  PAYMENT CONTROLLER
//  Gestion des paiements
// ─────────────────────────────────────────────

class PaymentController {
  final _paymentRequest = PaymentRequest();
  final _cashierRequest = CashierRequest();
  final _saleRequest = SaleRequest();
  final _transactionRequest = TransactionHistoryRequest();

  // ───────────────────────────────────────────
  //  CRUD OPÉRATIONS
  // ───────────────────────────────────────────

  /// Retourne tous les paiements d'une vente
  Future<List<Payment>> getBySale(int saleId) async {
    return await _paymentRequest.getBySale(saleId);
  }

  /// Retourne tous les paiements d'une caisse
  Future<List<Payment>> getByCashier(int cashierId) async {
    return await _paymentRequest.getByCashier(cashierId);
  }

  /// Retourne un paiement par son ID
  Future<Payment?> getById(int id) async {
    try {
      return await _paymentRequest.getOne(id);
    } catch (_) {
      return null;
    }
  }

  /// Retourne une transaction par son ID
  Future<TransactionHistory?> getTransaction(int transactionId) async {
    try {
      return await _transactionRequest.getOne(transactionId);
    } catch (_) {
      return null;
    }
  }

  /// Ajoute un paiement
  Future<void> add(Payment payment) async {
    _validatePayment(payment);

    final cashier = await _getActiveCashier();

    await _updateCashier(cashier, payment.amount);
    await _paymentRequest.store(payment.toMap());
  }

  /// Valide une transaction (vente)
  Future<void> validateTransaction(int saleId) async {
    final sale = await _saleRequest.getOne(saleId);
    await _saleRequest.update(sale.id, sale.copyWith(status: 'valider').toMap());
  }

  /// Supprime un paiement et ajuste la caisse
  Future<void> remove(Payment payment) async {
    final cashier = await _getActiveCashier();

    await _updateCashier(cashier, -payment.amount);
    await _paymentRequest.delete(payment.id);
  }

  // ───────────────────────────────────────────
  //  STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le total des paiements par méthode pour une caisse
  Future<Map<String, int>> getTotalByMethod(int cashierId) async {
    final payments = await getByCashier(cashierId);
    return payments.fold<Map<String, int>>(
      {},
      (totals, payment) => totals
        ..update(
          payment.method,
          (current) => current + payment.amount,
          ifAbsent: () => payment.amount,
        ),
    );
  }

  /// Retourne le nombre total de paiements
  Future<int> getCount(int cashierId) async {
    final payments = await getByCashier(cashierId);
    return payments.length;
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Valide les données d'un paiement
  void _validatePayment(Payment payment) {
    if (payment.amount <= 0) {
      throw CustomException(message: 'Le montant doit être supérieur à zéro');
    }
    if (payment.method.isEmpty) {
      throw CustomException(message: 'La méthode de paiement est requise');
    }
  }

  /// Récupère la caisse active
  Future<Cashier> _getActiveCashier() async {
    final cashier = await _cashierRequest.getLast();
    if (cashier == null) {
      throw CustomException(message: 'Aucune caisse active');
    }
    return cashier;
  }

  /// Met à jour la caisse avec un montant
  Future<void> _updateCashier(Cashier cashier, int amount) async {
    await _cashierRequest.update(
      cashier.id,
      cashier.copyWith(
        payment: cashier.payment + amount,
        total: cashier.total + amount,
      ).toMap(),
    );
  }
}
