import 'package:equatable/equatable.dart';

class Cart extends Equatable {
  final int? id;
  final String? name;
  final String? description;
  final int productId;
  final int quantity;
  final int paymentId;
  final int unitAmount;
  final int discount;
  final int total;

  const Cart({
    required this.id,
    required this.name,
    required this.description,
    required this.productId,
    required this.quantity,
    required this.paymentId,
    required this.unitAmount,
    required this.discount,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id!,
      'product_id': productId,
      'quantity': quantity,
      'total': total,
      'payment_id': paymentId,
      'discount': discount,
      'unit_amount': unitAmount,
    };
  }

  factory Cart.fromMap(Map<String, dynamic> map) {
    return Cart(
      id: int.parse(map['id']),
      productId: int.parse(map['product_id']),
      quantity: int.parse(map['quantity']),
      unitAmount: int.parse(map['unit_amount']),
      paymentId: int.parse(map['payment_id']),
      total: int.parse(map['total']),
      discount: int.parse(map['discount']),
      name: map['name'],
      description: map['description'],
    );
  }

  Cart copyWith({
    int? id,
    String? name,
    String? description,
    int? productId,
    int? quantity,
    int? paymentId,
    int? unitAmount,
    int? discount,
    int? total,
  }) {
    return Cart(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      paymentId: paymentId ?? this.paymentId,
      unitAmount: unitAmount ?? this.unitAmount,
      discount: discount ?? this.discount,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [productId];
}
