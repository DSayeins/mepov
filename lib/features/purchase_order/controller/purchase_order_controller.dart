import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/purchase_order.dart';
import 'package:mepov/cores/models/purchase_order_item.dart';
import 'package:mepov/cores/request/movement_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/purchase_order_item_request.dart';
import 'package:mepov/cores/request/purchase_order_request.dart';

// ─────────────────────────────────────────────
//  PURCHASE ORDER CONTROLLER
// ─────────────────────────────────────────────

class PurchaseOrderController {
  final _orderRequest = PurchaseOrderRequest();
  final _itemRequest = PurchaseOrderItemRequest();
  final _productRequest = ProductRequest();
  final _movementRequest = MovementRequest();

  // ── Lecture ─────────────────────────────────

  Future<List<PurchaseOrder>> getAll() => _orderRequest.getAll(order: 'date DESC');

  Future<List<PurchaseOrderItem>> getItems(int orderId) => _itemRequest.getByOrder(orderId);

  // ── Création ─────────────────────────────────

  /// Crée un bon de commande avec ses lignes.
  Future<PurchaseOrder> create({
    required PurchaseOrder order,
    required List<PurchaseOrderItem> items,
  }) async {
    if (items.isEmpty) throw CustomException(message: 'Le bon de commande doit contenir au moins un article');

    // Calcul du montant total
    final total = items.fold<int>(0, (sum, item) => sum + item.totalPrice);
    final orderId = await _orderRequest.store(order.copyWith(totalAmount: total).toMap());

    // Insertion des lignes
    for (final item in items) {
      await _itemRequest.store(item.copyWith(purchaseOrderId: orderId).toMap());
    }

    return (await _orderRequest.getOne(orderId)).copyWith(totalAmount: total);
  }

  // ── Réception ────────────────────────────────

  /// Marque le bon comme reçu et met à jour le stock de chaque article.
  /// Crée un mouvement d'entrée par produit pour la traçabilité.
  Future<void> receive(PurchaseOrder order) async {
    if (order.isReceived) throw CustomException(message: 'Ce bon de commande a déjà été réceptionné');

    final items = await _itemRequest.getByOrder(order.id);

    for (final item in items) {
      // Mise à jour du stock
      final product = await _productRequest.getOne(item.productId);
      final newQty = product.quantity + item.quantity;
      await _productRequest.update(product.id, product.copyWith(quantity: newQty).toMap());

      // Mouvement d'entrée
      final movement = Movement(
        id: 0,
        productId: item.productId,
        quantity: item.quantity,
        origin: order.supplierName,
        destination: 'Stock',
        type: 'entrée',
        description: 'Réception BC#${order.id} — ${order.supplierName}',
        date: DateTime.now(),
      );
      await _movementRequest.store(movement.toMap());
    }

    // Passage en statut "reçu"
    await _orderRequest.update(order.id, order.copyWith(status: PurchaseOrderStatus.received).toMap());
  }

  // ── Suppression ──────────────────────────────

  /// Supprime un bon de commande (uniquement si en attente).
  Future<void> delete(int id) async {
    final order = await _orderRequest.getOne(id);
    if (order.isReceived) throw CustomException(message: 'Impossible de supprimer un bon déjà réceptionné');
    await _itemRequest.deleteByOrder(id);
    await _orderRequest.delete(id);
  }
}
