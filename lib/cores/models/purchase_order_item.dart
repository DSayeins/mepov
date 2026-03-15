// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class PurchaseOrderItem extends Equatable {
  const PurchaseOrderItem({
    required this.id,
    required this.purchaseOrderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final int id;
  final int purchaseOrderId;
  final int productId;
  final String productName;
  final int quantity;
  final int unitPrice;

  int get totalPrice => quantity * unitPrice;

  PurchaseOrderItem copyWith({
    int? id,
    int? purchaseOrderId,
    int? productId,
    String? productName,
    int? quantity,
    int? unitPrice,
  }) {
    return PurchaseOrderItem(
      id: id ?? this.id,
      purchaseOrderId: purchaseOrderId ?? this.purchaseOrderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  Map<String, dynamic> toMap() => {
    'purchaseOrderId': purchaseOrderId,
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory PurchaseOrderItem.fromMap(Map<dynamic, dynamic> map) => PurchaseOrderItem(
    id: (map['id'] as num?)?.toInt() ?? 0,
    purchaseOrderId: (map['purchaseOrderId'] as num?)?.toInt() ?? 0,
    productId: (map['productId'] as num?)?.toInt() ?? 0,
    productName: (map['productName'] ?? '') as String,
    quantity: (map['quantity'] as num?)?.toInt() ?? 0,
    unitPrice: (map['unitPrice'] as num?)?.toInt() ?? 0,
  );

  @override
  List<Object> get props => [id, purchaseOrderId, productId, productName, quantity, unitPrice];
}
