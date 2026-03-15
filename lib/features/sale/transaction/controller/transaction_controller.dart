import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/request/customer_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

// ─────────────────────────────────────────────
//  TRANSACTION CONTROLLER
//  Gestion des transactions et crédits
// ─────────────────────────────────────────────

class TransactionController {
  final _saleRequest = SaleRequest();
  final _customerRequest = CustomerRequest();

  // ───────────────────────────────────────────
  //  DONNÉES
  // ───────────────────────────────────────────

  /// Retourne toutes les ventes d'une caisse.
  Future<List<Sale>> getByCashier(int cashierId) => _saleRequest.getByCashier(cashierId);

  /// Retourne toutes les ventes à crédit.
  Future<List<Sale>> getCredits() => _saleRequest.getCredits();

  /// Retourne tous les clients.
  Future<List<Customer>> getCustomers() => _customerRequest.getAll();

  /// Retourne les meilleurs vendeurs.
  Future<List<BestSeller>> getBestSellers() => _saleRequest.getBestSellers();
}
