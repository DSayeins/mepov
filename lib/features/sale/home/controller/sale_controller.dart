import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/refund_item.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/movement_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/refund_item_request.dart';
import 'package:mepov/cores/request/refund_request.dart';
import 'package:mepov/cores/request/sale_item_request.dart';
import 'package:mepov/cores/request/sale_request.dart';

// ─────────────────────────────────────────────
//  SALE CONTROLLER
//  Gestion des ventes et remboursements
// ─────────────────────────────────────────────

class SaleController {
  final _saleRequest = SaleRequest();
  final _paymentRequest = PaymentRequest();
  final _refundRequest = RefundRequest();
  final _saleItemRequest = SaleItemRequest();
  final _refundItemRequest = RefundItemRequest();
  final _movementRequest = MovementRequest();
  final _productRequest = ProductRequest();
  final _cashierRequest = CashierRequest();

  // ───────────────────────────────────────────
  //  VENTE AU COMPTANT
  // ───────────────────────────────────────────

  /// Enregistre une vente au comptant
  Future<void> storeCashSale(List<CartData> carts, SaleData saleData) async {
    _validateCart(carts);
    _validateSaleData(saleData);

    final cashier = await _getActiveCashier();

    // Mise à jour de la caisse
    await _updateCashier(cashier, payment: saleData.net, total: saleData.net);

    // Création de la vente
    final sale = Sale(
      id: 0,
      brut: saleData.amount,
      date: DateTime.now(),
      discount: saleData.discount,
      net: saleData.net,
      type: saleData.transactionType,
      status: 'payer',
      remain: 0,
    );
    final saleId = await _saleRequest.store(sale.toMap());

    // Création du paiement
    final payment = Payment(
      id: 0,
      saleId: saleId,
      cashierId: cashier.id,
      amount: saleData.net,
      date: DateTime.now(),
      method: saleData.paymentMethod,
      discount: saleData.discount,
    );
    await _paymentRequest.store(payment.toMap());

    // Mise à jour des stocks et création des mouvements
    await _processSaleItems(carts, saleId, 'vente');
  }

  // ───────────────────────────────────────────
  //  VENTE À CRÉDIT
  // ───────────────────────────────────────────

  /// Enregistre une vente à crédit
  Future<void> storeCreditSale(List<CartData> carts, CreditSaleData data) async {
    _validateCart(carts);
    _validateCreditData(data);

    // Création de la vente
    final sale = Sale(
      id: 0,
      customerId: data.customerId,
      brut: data.brut,
      date: DateTime.now(),
      discount: data.discount,
      net: data.net,
      type: data.transactionType,
      status: 'encours',
      remain: data.net,
    );
    final saleId = await _saleRequest.store(sale.toMap());

    // Mise à jour des stocks et création des mouvements
    await _processSaleItems(carts, saleId, 'crédit');
  }

  // ───────────────────────────────────────────
  //  REMBOURSEMENT
  // ───────────────────────────────────────────

  /// Enregistre un remboursement
  Future<void> storeRefund(List<CartData> carts, RefundData data) async {
    _validateCart(carts);
    _validateRefundData(data);

    final cashier = await _getActiveCashier();

    // Mise à jour de la caisse
    await _updateCashier(cashier, total: -data.net, refund: data.net);

    // Création du remboursement
    final refund = Refund(
      id: 0,
      brut: data.brut,
      date: DateTime.now(),
      discount: data.discount,
      net: data.net,
      cashierId: cashier.id,
      saleId: data.saleId,
      description: data.description,
    );
    final refundId = await _refundRequest.store(refund.toMap());

    // Mise à jour des stocks et création des mouvements
    await _processRefundItems(carts, refundId);
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Valide le panier
  void _validateCart(List<CartData> carts) {
    if (carts.isEmpty) {
      throw CustomException(message: 'Le panier ne peut pas être vide');
    }
  }

  /// Valide les données de vente
  void _validateSaleData(SaleData data) {
    if (data.net <= 0) {
      throw CustomException(message: 'Le montant net doit être supérieur à zéro');
    }
    if (data.paymentMethod.isEmpty) {
      throw CustomException(message: 'La méthode de paiement est requise');
    }
  }

  /// Valide les données de crédit
  void _validateCreditData(CreditSaleData data) {
    if (data.net <= 0) {
      throw CustomException(message: 'Le montant net doit être supérieur à zéro');
    }
    if (data.customerId <= 0) {
      throw CustomException(message: 'Le client est requis');
    }
  }

  /// Valide les données de remboursement
  void _validateRefundData(RefundData data) {
    if (data.net <= 0) {
      throw CustomException(message: 'Le montant doit être supérieur à zéro');
    }
  }

  /// Traite les items d'une vente
  Future<void> _processSaleItems(List<CartData> carts, int saleId, String type) async {
    for (final cart in carts) {
      final product = await _getProduct(cart.productId);

      // Création du mouvement
      final movement = Movement(
        id: 0,
        productId: cart.productId,
        quantity: -cart.quantity,
        origin: 'boutique',
        destination: 'client',
        type: 'sortie',
        description: type,
        date: DateTime.now(),
      );

      // Mise à jour du stock
      await _productRequest.update(
        product.id,
        product.copyWith(quantity: product.quantity - cart.quantity).toMap(),
      );

      // Enregistrement du mouvement
      await _movementRequest.store(movement.toMap());

      // Enregistrement de l'item de vente
      final brutItem = cart.price * cart.quantity;
      final netItem = brutItem - cart.discount;
      await _saleItemRequest.store(
        SaleItem(
          id: 0,
          productId: cart.productId,
          saleId: saleId,
          quantity: cart.quantity,
          discount: cart.discount,
          brut: brutItem,
          net: netItem,
        ).toMap(),
      );
    }
  }

  /// Traite les items d'un remboursement
  Future<void> _processRefundItems(List<CartData> carts, int refundId) async {
    for (final cart in carts) {
      final product = await _getProduct(cart.productId);

      // Création du mouvement
      final movement = Movement(
        id: 0,
        productId: cart.productId,
        quantity: cart.quantity,
        origin: 'client',
        destination: 'boutique',
        type: 'entrée',
        description: 'remboursement',
        date: DateTime.now(),
      );

      // Mise à jour du stock
      await _productRequest.update(
        product.id,
        product.copyWith(quantity: product.quantity + cart.quantity).toMap(),
      );

      // Enregistrement du mouvement
      await _movementRequest.store(movement.toMap());

      // Enregistrement de l'item de remboursement
      await _refundItemRequest.store(
        RefundItem(
          id: 0,
          productId: cart.productId,
          quantity: cart.quantity,
          refundId: refundId,
        ).toMap(),
      );
    }
  }

  /// Récupère un produit par son ID
  Future<Product> _getProduct(int productId) async {
    try {
      return await _productRequest.getOne(productId);
    } catch (_) {
      throw CustomException(message: AppTexts.errorNotFound);
    }
  }

  /// Récupère la caisse active
  Future<Cashier> _getActiveCashier() async {
    var cashier = await _cashierRequest.getLast();

    if (cashier == null) {
      throw CustomException(message: 'Aucune caisse active');
    }

    final lastDate = cashier.date;
    final nowDate = DateTime.now();

    // Si on est un nouveau jour, créer une nouvelle caisse
    if (!_isSameDay(lastDate, nowDate)) {
      final tabNumber = cashier.number.split('-');
      final number = '${tabNumber[0]}-${int.parse(tabNumber[1]) + 1}';

      cashier = Cashier(
        id: 0,
        number: number,
        date: nowDate,
        payment: 0,
        expense: 0,
        refund: 0,
        total: 0,
      );

      final id = await _cashierRequest.store(cashier.toMap());
      cashier = await _cashierRequest.getOne(id);
    }

    return cashier;
  }

  /// Met à jour la caisse
  Future<void> _updateCashier(Cashier cashier, {int? payment, int? total, int? refund}) async {
    await _cashierRequest.update(
      cashier.id,
      cashier.copyWith(
        payment: payment != null ? cashier.payment + payment : cashier.payment,
        total: total != null ? cashier.total + total : cashier.total,
        refund: refund != null ? cashier.refund + refund : cashier.refund,
      ).toMap(),
    );
  }

  /// Vérifie si deux dates sont le même jour
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

// ─────────────────────────────────────────────
//  DATA CLASSES
//  Classes de données pour les paramètres
// ─────────────────────────────────────────────

class SaleData {
  final int amount;
  final int net;
  final int discount;
  final String transactionType;
  final String paymentMethod;

  SaleData({
    required this.amount,
    required this.net,
    required this.discount,
    required this.transactionType,
    required this.paymentMethod,
  });
}

class CreditSaleData {
  final int brut;
  final int net;
  final int discount;
  final int customerId;
  final String transactionType;

  CreditSaleData({
    required this.brut,
    required this.net,
    required this.discount,
    required this.customerId,
    required this.transactionType,
  });
}

class RefundData {
  final int brut;
  final int net;
  final int discount;
  final String description;
  final int saleId;

  RefundData({
    required this.brut,
    required this.net,
    required this.discount,
    required this.description,
    this.saleId = 0,
  });
}
