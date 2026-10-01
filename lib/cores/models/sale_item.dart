import 'package:equatable/equatable.dart';

class SaleItem extends Equatable {
  const SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.reduction = 0,
    this.hasPromotion = false,
  });

  final String id;
  final String saleId;
  final String productId;

  /// Nom dénormalisé — conserve l'intitulé au moment de la vente.
  final String productName;

  final int quantity;
  final int unitPrice;

  /// Réduction en montant fixe appliquée à la ligne.
  final int reduction;

  /// Vrai si la réduction provient d'une promotion automatique (non modifiable manuellement).
  final bool hasPromotion;

  int get subtotal => quantity * unitPrice - reduction;

  Map<String, dynamic> toMap() => {
    'sale_id': saleId,
    'product_id': productId,
    'product_name': productName,
    'quantity': quantity,
    'unit_price': unitPrice,
    'reduction': reduction,
  };

  factory SaleItem.fromMap(Map<String, dynamic> map) => SaleItem(
    id: map['id'] as String,
    saleId: map['sale_id'] as String,
    productId: map['product_id'] as String,
    productName: map['product_name'] as String,
    quantity: map['quantity'] as int,
    unitPrice: map['unit_price'] as int,
    reduction: map['reduction'] as int? ?? 0,
  );

  SaleItem copyWith({
    String? id,
    String? saleId,
    String? productId,
    String? productName,
    int? quantity,
    int? unitPrice,
    int? reduction,
    bool? hasPromotion,
  }) => SaleItem(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
    reduction: reduction ?? this.reduction,
    hasPromotion: hasPromotion ?? this.hasPromotion,
  );

  @override
  List<Object?> get props => [id, saleId, productId, productName, quantity, unitPrice, reduction];
}
