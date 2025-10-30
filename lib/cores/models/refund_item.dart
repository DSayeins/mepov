import 'package:equatable/equatable.dart';

class RefundItem extends Equatable {
  final int id;
  final int refundId;
  final int productId;
  final int quantity;

  const RefundItem({
    required this.id,
    required this.refundId,
    required this.productId,
    required this.quantity,
  });

  RefundItem copyWith({
    int? id,
    int? refundId,
    int? productId,
    int? quantity,
  }) {
    return RefundItem(
      id: id ?? this.id,
      refundId: refundId ?? this.refundId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'refundId': refundId,
      'productId': productId,
      'quantity': quantity,
    };
  }

  factory RefundItem.fromMap(Map<String, dynamic> map) {
    return RefundItem(
      id: (map['id'] ?? 0) as int,
      refundId: (map['refundId'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props => [id, refundId, productId, quantity];
}
